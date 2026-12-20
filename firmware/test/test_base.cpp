// g++ -std=c++17 -Wall -Wextra -I../include test_base.cpp -o t && ./t [folder for sample status.json / history.json]
#include "station.h"
#include <cstdio>
#include <fstream>
#include <random>
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)
static std::string hist(const Station& s) { std::string o; s.historyJson([&](const std::string& p) { o += p; }); return o; }
static bool has(const std::string& s, const char* f) { return s.find(f) != std::string::npos; }
int main(int argc, char** argv) {
  Telemetry t, u; t.rpm = 900; t.wind = 7; t.state = uint8_t(State::RUN); t.flags = F_GATE_OPEN | F_ROTOR_FREE;
  CHECK(parseTelemetry(&t, sizeof t, u) && u.rpm == 900);
  CHECK(!parseTelemetry(&t, sizeof t - 1, u));
  { Telemetry b = t; b.magic++; CHECK(!parseTelemetry(&b, sizeof b, u)); b = t; b.rpm = NAN; CHECK(!parseTelemetry(&b, sizeof b, u));
    b = t; b.state = 99; CHECK(!parseTelemetry(&b, sizeof b, u)); }
  { Station s; CHECK(has(s.statusJson(), "\"state\":\"offline\"")); CHECK(has(s.statusJson(), "\"watts\":null")); CHECK(hist(s).back() == '}');
    s.onHead(t); s.tick(); CHECK(s.headOnline()); CHECK(has(s.statusJson(), "\"mast_locked\":true"));
    for (int i = 0; i < 6; i++) s.tick();
    CHECK(!s.headOnline()); CHECK(has(s.statusJson(), "\"rpm\":null")); }
  { Station s; s.sensorOk = true; s.volts = 13; s.amps = 2;      // 26 W for 30 h
    for (int i = 0; i < 30 * 3600; i++) s.tick();
    CHECK(s.count() == 1440); CHECK(std::fabs(s.totalWh - 780) < .1); CHECK(std::fabs(s.dayWh() - 624) < .1);
    s.amps = -2; for (int i = 0; i < 3600; i++) s.tick();
    CHECK(std::fabs(s.totalWh - 780) < .1); CHECK(s.at(1439).watts < -25); CHECK(s.at(0).watts > 25);
    CHECK(std::isnan(s.at(0).rpm)); CHECK(has(hist(s), "null")); }
  if (argc > 1) {                                                // simulated day for previewing the page
    Station s; s.sensorOk = true; std::mt19937 r(3); std::normal_distribution<float> n; float w = 5; s.totalWh = 4210;
    for (int i = 0; i < 86400; i++) {
      w += (5.5f + 2.5f * std::sin(i / 86400.f * 6.28f) - w) * .004f + n(r) * .1f; w = std::max(0.f, w);
      const bool off = i > 40000 && i < 43000;
      t.wind = w; t.rpm = w > 3 ? w * 85 : 0; t.yaw = 135; t.vane = 6;
      if (!off) s.onHead(t);
      const float p = w > 3 ? .5f * 1.225f * .231f * w * w * w * .28f * .75f * 1.5f * (1 + .1f * n(r)) : 0;
      s.volts = 12.9f + .02f * p; s.amps = p / s.volts; s.tick();
    }
    std::ofstream(std::string(argv[1]) + "/status.json") << s.statusJson();
    std::ofstream(std::string(argv[1]) + "/history.json") << hist(s);
  }
  puts(fails ? "FAILED" : "BASE: ALL PASSED"); return fails != 0;
}
