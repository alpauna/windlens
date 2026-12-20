// The one-way status packet: head -> base, UDP broadcast, once a second.
#pragma once
#include <cmath>
#include <cstring>
#include "control.h"

constexpr uint16_t TELEMETRY_PORT = 4210;
enum : uint8_t { F_GATE_OPEN = 1, F_GATE_SHUT = 2, F_ROTOR_FREE = 4, F_PIN_OUT = 8 };

struct Telemetry {
  uint32_t magic = 0x574C4E53;  // "WLNS"
  uint8_t version = 1, state = 0, fault = 0, flags = 0;
  uint32_t uptime = 0;
  float rpm = 0, wind = 0, yaw = 0, vane = 0, batt = 0;
};
static_assert(sizeof(Telemetry) == 32, "packet layout changed: bump version");

inline bool parseTelemetry(const void* data, size_t len, Telemetry& out) {
  Telemetry t;
  if (len != sizeof t) return false;
  std::memcpy(&t, data, sizeof t);
  if (t.magic != Telemetry().magic || t.version != Telemetry().version) return false;
  if (t.state > uint8_t(State::FAULT) || t.fault > uint8_t(Fault::MAST_PIN)) return false;
  for (float f : {t.rpm, t.wind, t.yaw, t.vane, t.batt}) if (!std::isfinite(f) || std::fabs(f) > 1e5f) return false;
  out = t;
  return true;
}
inline const char* stateName(uint8_t s) {
  static const char* n[] = {"shut", "opening", "spooling", "calm", "running", "closing", "fault"};
  return s < 7 ? n[s] : "unknown";
}
inline const char* faultName(uint8_t f) {
  static const char* n[] = {"none", "overspeed", "gate", "battery", "rpm_sensor", "wind_sensor", "yaw_sensor",
                            "vane_sensor", "yaw_limit", "yaw_stall", "yaw_reversed", "mast_pin"};
  return f < 12 ? n[f] : "unknown";
}
