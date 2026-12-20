// g++ -std=c++17 -Wall -Wextra -I../include test_control.cpp -o t && ./t
#include "control.h"
#include <cstdio>
#include <cstdlib>
#include <random>
#include <algorithm>
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)

// Crude plant: rotor, sprung gate, winch, index pin, yaw drive.
struct Plant {
  Controller c; Outputs o; Inputs in;
  float wind = 0, dir = 0, yaw = 0, rpm = 0, gate = 0, cord = 0, batt = 13.2f;  // gate 1 = open
  bool gateJam = false, yawJam = false, pinJam = false, reversed = false, loadLost = false, reset = false;
  bool pinOut = false; int against = 0; float maxRpm = 0, maxYaw = 0;
  void step(float dt = 0.05f) {
    if (o.winch > 0) { gate = std::min(1.f, gate + dt / 12); cord = std::min(cord, 1 - gate); cord = 0; }
    if (o.winch < 0) cord = std::min(1.f, cord + dt / 12);
    if (!o.gateHold && !gateJam) gate = std::max(0.f, gate - dt / 1.5f);
    const float through = wind * (0.2f + 0.8f * gate) * std::max(0.f, std::cos(wrap180(dir - yaw) * 0.01745f));
    const float tgt = !o.brakeRelease ? 0.05f * through * 85 : through * 85 * (loadLost ? 1.8f : 1.f);
    rpm += (tgt - rpm) * dt / 1.5f;
    if (o.pinRelease) pinOut = !pinJam;
    else if (std::fabs(std::remainder(yaw, 15.f)) < 0.4f) pinOut = false;
    if (!yawJam) yaw += o.yaw * 4.2f * dt * (reversed ? -1 : 1);
    against = (o.yaw != 0 && !pinOut) ? against + 1 : 0;   // one step is the controller seeing the pin drop
    CHECK(against <= 1);                                  // any longer is driving against the pin
    in.wind = wind; in.rpm = rpm; in.yaw = yaw; in.vane = wrap180(dir - yaw); in.batt = batt;
    in.yawOk = in.vaneOk = in.battOk = true;
    in.limitPlus = yaw > 300; in.limitMinus = yaw < -300; in.pinOut = pinOut;
    in.gateOpen = gate > .98f; in.gateClosed = gate < .02f; in.spoolHome = cord > .98f; in.reset = reset;
    o = c.step(in, dt);
    maxRpm = std::max(maxRpm, rpm); maxYaw = std::max(maxYaw, std::fabs(yaw));
  }
  void run(float s) { for (int i = 0; i < s * 20; i++) step(); }
  bool safe() const { return !o.gateHold && !o.brakeRelease && !o.pinRelease && o.yaw == 0 && o.winch == 0; }
};
static Plant running() { Plant p; p.wind = 6; p.run(700); CHECK(p.c.state == State::RUN); return p; }

int main() {
  { Plant p; p.wind = 6; p.run(590); CHECK(p.c.state == State::CLOSED); p.run(110); CHECK(p.c.state == State::RUN); }
  { Plant p = running(); p.wind = 18; p.run(30); CHECK(p.c.state == State::CLOSED); CHECK(p.gate == 0); CHECK(p.safe());
    p.run(3600); CHECK(p.c.state == State::CLOSED); p.wind = 6; p.run(800); CHECK(p.c.state == State::RUN); }
  { Plant p = running(); p.wind = 12; p.loadLost = true; p.run(20); CHECK(p.gate == 0); CHECK(p.safe());
    printf("load lost at 12 m/s: peak %.0f rpm\n", p.maxRpm); }
  { Plant p = running(); p.gateJam = true; p.wind = 16; p.run(10); CHECK(p.c.fault == Fault::GATE || p.c.fault == Fault::OVERSPEED);
    CHECK(p.safe()); p.run(30); CHECK(p.rpm < 400); }
  { Plant p = running(); p.batt = 15.6f; p.run(5); CHECK(p.c.fault == Fault::BATTERY); CHECK(p.safe()); }
  { Plant p = running(); p.wind = 1; p.run(600); CHECK(p.c.state == State::CALM); CHECK(!p.o.brakeRelease); }
  { Plant p = running(); p.yawJam = true; p.dir = 90; p.run(120); CHECK(p.c.fault == Fault::YAW_STALL); CHECK(p.safe()); }
  { Plant p = running(); p.reversed = true; p.dir = 90; p.run(120); CHECK(p.c.fault == Fault::YAW_REVERSED); }
  { Plant p = running(); p.pinJam = true; p.dir = 90; p.run(120); CHECK(p.c.fault == Fault::MAST_PIN); CHECK(p.yaw == 0); }
  { Plant p = running(); p.dir = 90; p.run(150); CHECK(std::fabs(wrap180(p.dir - p.yaw)) < 20); CHECK(p.c.yawState == YawState::LOCKED);
    p.reset = true; p.run(1); CHECK(p.c.state == State::RUN); }
  { Plant p = running(); p.batt = 9; p.run(5); p.batt = 13; p.run(60); CHECK(p.c.state == State::FAULT);
    p.reset = true; p.run(1); CHECK(p.c.state == State::CLOSED); }
  for (int s : {1, -1}) {   // wind that keeps circling one way: the cable-wrap case
    Plant p = running(); int unwinds = 0; float prev = 0;
    for (int i = 0; i < 20 * 3600 * 6; i++) { p.dir += s * 360.f / (1800 * 20); p.step();
      if (p.c.yawState == YawState::RELEASING && std::fabs(p.c.target - p.yaw) > 200 && p.c.target != prev) { unwinds++; prev = p.c.target; } }
    CHECK(p.c.fault == Fault::NONE); CHECK(p.maxYaw < 290); CHECK(unwinds >= 8);
    printf("wind circling %+d, 12 turns: max twist %.0f deg, %d unwinds\n", s, p.maxYaw, unwinds);
  }
  { // calm unwind
    Plant p = running(); for (int i = 0; i < 20 * 1500; i++) { p.dir += 240.f / (1500 * 20); p.step(); }
    p.run(120); CHECK(p.yaw > 200); p.wind = 1; p.run(400); CHECK(std::fabs(p.yaw) < 180); CHECK(p.c.fault == Fault::NONE); }
  std::mt19937 r(7); std::normal_distribution<float> n; float worst = 0, rpm = 0; int faults = 0;
  for (int k = 0; k < 40; k++) {  // 40 random days
    Plant p; float w = 7, d = 0;
    for (int i = 0; i < 20 * 86400; i++) {
      if (i % 20 == 0) { w += (7 - w) * .002f + n(r) * .25f; w = std::clamp(w, 0.f, 30.f); d += n(r) * 2.5f; p.wind = std::max(0.f, w + n(r) * .6f); p.dir = d + n(r) * 10; }
      p.step(); }
    worst = std::max(worst, p.maxYaw); rpm = std::max(rpm, p.maxRpm);
    if (p.c.fault != Fault::NONE) { faults++; printf("  day %d fault %d\n", k, (int)p.c.fault); }
  }
  printf("40 random days: max twist %.0f deg, peak %.0f rpm, %d faults\n", worst, rpm, faults);
  CHECK(worst < 300); CHECK(rpm < 1200); CHECK(faults == 0);
  puts(fails ? "FAILED" : "ALL PASSED"); return fails != 0;
}
