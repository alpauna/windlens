// Base station data: latest readings, 24 h of one-minute averages, energy, JSON. No Arduino code (test/test_base.cpp).
#pragma once
#include <cstdarg>
#include <cstdio>
#include <string>
#include <vector>
#include "telemetry.h"

struct Sample { float watts, volts, rpm, wind; };   // NAN = no data that minute

class Station {
 public:
  static constexpr int MINUTES = 1440;
  static constexpr uint32_t HEAD_TIMEOUT_S = 5;
  double totalWh = 0;                               // restored from flash by the caller
  bool sensorOk = false; float volts = 0, amps = 0;

  void onHead(const Telemetry& t) { head_ = t; heard_ = true; age_ = 0; }
  bool headOnline() const { return heard_ && age_ <= HEAD_TIMEOUT_S; }
  float watts() const { return volts * amps; }

  // Call once a second.
  void tick() {
    if (age_ < 1000000) age_++;
    if (sensorOk) { w_.add(watts()); v_.add(volts); if (watts() > 0) totalWh += watts() / 3600.0; }
    if (headOnline()) { r_.add(head_.rpm); s_.add(head_.wind); }
    if (++sec_ < 60) return;
    sec_ = 0;
    if (ring_.empty()) ring_.reserve(MINUTES);
    const Sample m{w_.take(), v_.take(), r_.take(), s_.take()};
    if (int(ring_.size()) < MINUTES) ring_.push_back(m); else { ring_[next_] = m; next_ = (next_ + 1) % MINUTES; }
  }
  int count() const { return ring_.size(); }
  const Sample& at(int i) const { return ring_[(next_ + i) % ring_.size()]; }   // 0 = oldest
  double dayWh() const {
    double s = 0; for (const Sample& m : ring_) if (m.watts > 0) s += m.watts / 60.0; return s;
  }

  std::string statusJson() const {
    std::string j = "{";
    const bool on = headOnline();
    add(j, "\"head_online\":%s,\"head_age_s\":", on ? "true" : "false");
    if (heard_) add(j, "%u", unsigned(age_)); else j += "null";
    add(j, ",\"state\":\"%s\",\"fault\":\"%s\"", on ? stateName(head_.state) : "offline", on ? faultName(head_.fault) : "unknown");
    num(j, "rpm", head_.rpm, 0, on); num(j, "wind_ms", head_.wind, 1, on);
    num(j, "twist_deg", head_.yaw, 0, on); num(j, "wind_off_nose_deg", head_.vane, 0, on);
    flag(j, "gate_open", F_GATE_OPEN, on); flag(j, "gate_shut", F_GATE_SHUT, on);
    flag(j, "rotor_free", F_ROTOR_FREE, on); flag(j, "mast_locked", F_PIN_OUT, on, true);
    add(j, ",\"sensor_ok\":%s", sensorOk ? "true" : "false");
    num(j, "volts", volts, 2, sensorOk); num(j, "amps", amps, 2, sensorOk); num(j, "watts", watts(), 1, sensorOk);
    num(j, "wh_24h", dayWh(), 1, true); num(j, "wh_total", totalWh, 1, true);
    return j + "}";
  }
  // Streams in pieces so the ESP32 never holds the whole 24 h as text.
  template <class Send> void historyJson(Send send) const {
    std::string j = "{\"step_s\":60,\"columns\":[\"watts\",\"volts\",\"rpm\",\"wind_ms\"],\"rows\":[";
    for (int i = 0; i < count(); i++) {
      const Sample& m = at(i);
      j += i ? ",[" : "[";
      val(j, m.watts, 1); j += ','; val(j, m.volts, 2); j += ','; val(j, m.rpm, 0); j += ','; val(j, m.wind, 1);
      j += ']';
      if (j.size() > 1000) { send(j); j.clear(); }
    }
    send(j + "]}");
  }

 private:
  struct Mean { double s = 0; int n = 0; void add(float x) { s += x; n++; }
                float take() { const float m = n ? float(s / n) : NAN; s = 0; n = 0; return m; } };
  Telemetry head_; bool heard_ = false; uint32_t age_ = 0; int sec_ = 0, next_ = 0;
  Mean w_, v_, r_, s_;
  std::vector<Sample> ring_;

  static void add(std::string& j, const char* f, ...) {
    char b[96]; va_list a; va_start(a, f); vsnprintf(b, sizeof b, f, a); va_end(a); j += b;
  }
  static void val(std::string& j, double v, int dp) { if (std::isfinite(v)) add(j, "%.*f", dp, v); else j += "null"; }
  static void num(std::string& j, const char* k, double v, int dp, bool ok) { add(j, ",\"%s\":", k); val(j, ok ? v : NAN, dp); }
  void flag(std::string& j, const char* k, uint8_t bit, bool ok, bool invert = false) const {
    add(j, ",\"%s\":%s", k, !ok ? "null" : (((head_.flags & bit) != 0) != invert) ? "true" : "false");
  }
};
