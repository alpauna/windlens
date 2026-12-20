// WindLens control logic. No Arduino dependencies, so it runs in test/test_control.cpp on a PC.
// Rule: every output at 0 is the safe state (gate released and sprung shut, rotor shorted, mast pin in).
#pragma once
#include <cmath>
#include <cstdint>

struct Config {
  // Rotor. Low on purpose: trimmed hobby blades have no published limit. Raise only with a blade rating.
  float rpmClose = 1000, rpmTrip = 1200, rpmBrakeOk = 400;
  // Wind, m/s
  float windStart = 3.0f, windStop = 2.2f, windClose = 13.0f, windReopen = 10.0f;
  float reopenHold_s = 600, calmHold_s = 300;
  // Gate
  float gateShut_s = 4, gateOpen_s = 25, spool_s = 25, brakeWait_s = 15;
  // Battery at the controller (12 V system)
  float battMax = 15.2f, battMin = 10.0f, battHold_s = 2;
  // Yaw, degrees of cable twist from the centred position. + is clockwise from above.
  float yawSoft = 270;       // never target beyond this
  float yawSensorMax = 320;  // beyond this the reading is not believed
  float yawLimitAt = 285;    // limit switches must not trip inside this
  float deadband = 20, yawHold_s = 20, yawTol = 3, lockCreepMax_s = 14;
  float yawFast = 1.0f, yawSlow = 0.4f;
  float unwindAt = 180;
};

struct Inputs {
  float wind = 0, rpm = 0, yaw = 0, vane = 0, batt = 0;  // vane: wind relative to nose, + clockwise
  bool yawOk = false, vaneOk = false, battOk = false;
  bool limitPlus = false, limitMinus = false;            // true = tripped
  bool pinOut = false;                                   // mast pin confirmed retracted
  bool gateOpen = false, gateClosed = false, spoolHome = false;
  bool reset = false;
};

struct Outputs {
  float yaw = 0, winch = 0;       // -1..1. winch + lifts the gate, - pays cord back out
  bool pinRelease = false, gateHold = false, brakeRelease = false;
};

enum class State : uint8_t { CLOSED, OPENING, SPOOLING, CALM, RUN, CLOSING, FAULT };
enum class Fault : uint8_t { NONE, OVERSPEED, GATE, BATTERY, RPM_SENSOR, WIND_SENSOR, YAW_SENSOR,
                             VANE_SENSOR, YAW_LIMIT, YAW_STALL, YAW_REVERSED, MAST_PIN };
enum class YawState : uint8_t { LOCKED, RELEASING, MOVING, LOCKING };

inline float wrap180(float a) { a = std::fmod(a + 180.0f, 360.0f); if (a < 0) a += 360.0f; return a - 180.0f; }

class Controller {
 public:
  explicit Controller(Config c = Config()) : cfg(c) {}
  Config cfg;
  State state = State::CLOSED;
  Fault fault = Fault::NONE;
  YawState yawState = YawState::LOCKED;
  float gust = 0, windAvg = 0, target = 0;

  Outputs step(const Inputs& in, float dt) {
    if (first_) { gust = windAvg = in.wind; first_ = false; }
    gust += (in.wind - gust) * ema(dt, 2);
    windAvg += (in.wind - windAvg) * ema(dt, 30);
    t_ += dt;
    Outputs out;
    checkSensors(in, dt);
    runGate(in, dt, out);
    runYaw(in, dt, out);
    if (state == State::FAULT) out = Outputs();   // nothing energised, whatever ran above
    resetPrev_ = in.reset;
    return out;
  }

 private:
  bool first_ = true, resetPrev_ = true;
  float t_ = 0, quiet_ = 0, calm_ = 0, battT_ = 0, rpmT_ = 0, windT_ = 0;
  float ws_ = 0, wc_ = 0, offT_ = 0, yt_ = 0, markYaw_ = 0, markT_ = 0, startYaw_ = 0;
  int dir_ = 0;

  static float ema(float dt, float tau) { return dt / (tau + dt); }
  void go(State s) { state = s; t_ = 0; quiet_ = calm_ = 0; }
  void trip(Fault f) { if (state != State::FAULT) { fault = f; go(State::FAULT); yawState = YawState::LOCKED; } }
  static bool held(bool cond, float& timer, float dt, float limit) {
    timer = cond ? timer + dt : 0; return timer >= limit;
  }

  void checkSensors(const Inputs& in, float dt) {
    if (in.rpm >= cfg.rpmTrip) trip(Fault::OVERSPEED);
    if (!in.yawOk || std::fabs(in.yaw) > cfg.yawSensorMax) trip(Fault::YAW_SENSOR);
    if (!in.vaneOk) trip(Fault::VANE_SENSOR);
    // A switch that trips where the pot says there is room means one of them is wrong.
    if ((in.limitPlus && in.yaw < cfg.yawLimitAt) || (in.limitMinus && in.yaw > -cfg.yawLimitAt))
      trip(Fault::YAW_LIMIT);
    // High: dump load not working. Low: battery disconnected, so the rotor has no load.
    if (held(!in.battOk || in.batt > cfg.battMax || in.batt < cfg.battMin, battT_, dt, cfg.battHold_s))
      trip(Fault::BATTERY);
    if (held(state == State::RUN && windAvg > 6 && in.rpm < 30, rpmT_, dt, 60)) trip(Fault::RPM_SENSOR);
    if (held(in.rpm > 600 && in.wind < 1, windT_, dt, 60)) trip(Fault::WIND_SENSOR);
  }

  void runGate(const Inputs& in, float dt, Outputs& out) {
    const bool tooMuch = gust >= cfg.windClose || in.rpm >= cfg.rpmClose;
    switch (state) {
      case State::CLOSED:
        quiet_ = gust < cfg.windReopen ? quiet_ + dt : 0;
        if (quiet_ >= cfg.reopenHold_s && windAvg >= cfg.windStart) go(State::OPENING);
        break;
      case State::OPENING:                       // rotor stays braked until the gate is proven ready
        out.gateHold = true; out.winch = 1;
        if (tooMuch) { go(State::CLOSING); out.gateHold = false; out.winch = 0; }
        else if (in.gateOpen) { go(State::SPOOLING); out.winch = 0; }
        else if (t_ > cfg.gateOpen_s) trip(Fault::GATE);
        break;
      case State::SPOOLING:                      // slack cord, or the gate could not drop
        out.gateHold = true; out.winch = -1;
        if (!in.gateOpen) trip(Fault::GATE);
        else if (in.spoolHome) { go(State::CALM); out.winch = 0; }
        else if (t_ > cfg.spool_s) trip(Fault::GATE);
        break;
      case State::CALM:
        out.gateHold = true;
        if (!in.gateOpen || !in.spoolHome) trip(Fault::GATE);
        else if (tooMuch) { go(State::CLOSING); out.gateHold = false; }
        else if (windAvg >= cfg.windStart) go(State::RUN);
        break;
      case State::RUN:
        out.gateHold = out.brakeRelease = true;
        if (!in.gateOpen || !in.spoolHome) trip(Fault::GATE);
        else if (tooMuch) { go(State::CLOSING); out.gateHold = false; }
        else if (held(windAvg < cfg.windStop, calm_, dt, cfg.calmHold_s)) go(State::CALM);
        break;
      case State::CLOSING:                       // keep electrical load on while the gate drops
        out.brakeRelease = true;
        if (!in.gateClosed && t_ > cfg.gateShut_s) trip(Fault::GATE);
        else if (in.gateClosed && (in.rpm < cfg.rpmBrakeOk || t_ > cfg.brakeWait_s)) go(State::CLOSED);
        break;
      case State::FAULT:
        if (in.reset && !resetPrev_ && in.rpm < 200 && gust < cfg.windReopen) {
          fault = Fault::NONE; battT_ = rpmT_ = windT_ = 0; go(State::CLOSED);
        }
        break;
    }
  }

  void yawGo(YawState s, float yaw) { yawState = s; yt_ = 0; markYaw_ = yaw; markT_ = 0; }

  void runYaw(const Inputs& in, float dt, Outputs& out) {
    if (state == State::FAULT) return;
    // Average in the earth frame so the barrel's own motion does not smear it.
    const float a = (in.yaw + in.vane) * 0.01745329f, k = ema(dt, 15);
    ws_ += (std::sin(a) - ws_) * k; wc_ += (std::cos(a) - wc_) * k;
    const bool storm = gust >= cfg.windReopen && (state == State::CLOSED || state == State::CLOSING);
    yt_ += dt;

    if (yawState == YawState::LOCKED) {
      if (storm) { offT_ = 0; return; }
      const float err = wrap180(std::atan2(ws_, wc_) * 57.29578f - in.yaw);
      const bool windy = windAvg >= cfg.windStop;
      if (held(windy && std::fabs(err) > cfg.deadband, offT_, dt, cfg.yawHold_s)) {
        target = in.yaw + err;
        // Past the soft limit: take the other way round. This is what keeps the cable from winding up.
        if (target > cfg.yawSoft) target -= 360;
        if (target < -cfg.yawSoft) target += 360;
        begin(in);
      } else if (!windy && std::fabs(in.yaw) > cfg.unwindAt) {   // untwist while it costs nothing
        target = in.yaw > 0 ? in.yaw - 360 : in.yaw + 360;
        begin(in);
      }
      return;
    }
    if (yawState == YawState::RELEASING) {
      out.pinRelease = true;
      if (in.pinOut) yawGo(YawState::MOVING, in.yaw);
      else if (yt_ > 3) trip(Fault::MAST_PIN);
      return;
    }
    if (yawState == YawState::MOVING) {
      out.pinRelease = true;
      const bool there = dir_ > 0 ? in.yaw >= target - cfg.yawTol : in.yaw <= target + cfg.yawTol;
      if (there || storm) { yawGo(YawState::LOCKING, in.yaw); return; }
      if (!in.pinOut) { trip(Fault::MAST_PIN); return; }
      if (blocked(in)) { trip(Fault::YAW_LIMIT); return; }
      if ((in.yaw - startYaw_) * dir_ < -8) { trip(Fault::YAW_REVERSED); return; }
      markT_ += dt;
      if (markT_ >= 6) {
        if ((in.yaw - markYaw_) * dir_ < 3) { trip(Fault::YAW_STALL); return; }
        markT_ = 0; markYaw_ = in.yaw;
      }
      out.yaw = dir_ * cfg.yawFast;
      return;
    }
    // LOCKING: pin sprung against the index plate, creep until it drops into the next hole
    if (!in.pinOut) { yawGo(YawState::LOCKED, in.yaw); offT_ = 0; return; }
    if (blocked(in)) { trip(Fault::YAW_LIMIT); return; }
    if (yt_ > cfg.lockCreepMax_s) { trip(Fault::MAST_PIN); return; }
    out.yaw = dir_ * cfg.yawSlow;
  }

  bool blocked(const Inputs& in) const { return dir_ > 0 ? in.limitPlus : in.limitMinus; }
  void begin(const Inputs& in) {
    dir_ = target > in.yaw ? 1 : -1; startYaw_ = in.yaw; offT_ = 0;
    yawGo(YawState::RELEASING, in.yaw);
  }
};
