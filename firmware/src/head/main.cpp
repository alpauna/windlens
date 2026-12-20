// WindLens head controller (ESP32-S3 or classic ESP32). Wiring: docs/wiring.md. Logic: include/control.h
#include <Arduino.h>
#include <WiFi.h>
#include <WiFiUdp.h>
#include <Wire.h>
#include <esp_task_wdt.h>
#include "telemetry.h"

// Outputs need a 10k pulldown at the driver so reset = safe (the two DIR pins don't).
#if CONFIG_IDF_TARGET_ESP32S3   // avoids flash/octal PSRAM (26-37), USB (19/20), strapping pins
constexpr int P_YAW_PWM = 4, P_YAW_DIR = 5, P_WINCH_PWM = 6, P_WINCH_DIR = 7;
constexpr int P_MAGNET = 15, P_PIN = 16, P_BRAKE = 17;
constexpr int P_RPM = 18, P_ANEMO = 8, P_LIM_PLUS = 9, P_LIM_MINUS = 10, P_PIN_OUT = 11;
constexpr int P_GATE_OPEN = 12, P_GATE_SHUT = 13, P_SPOOL = 14, P_RESET = 21;
constexpr int P_SDA = 1, P_SCL = 2;
#elif CONFIG_IDF_TARGET_ESP32   // avoids 16/17 (WROVER PSRAM). 5 and 14 toggle at boot, so they are DIR only
constexpr int P_YAW_PWM = 19, P_YAW_DIR = 14, P_WINCH_PWM = 18, P_WINCH_DIR = 5;
constexpr int P_MAGNET = 23, P_PIN = 13, P_BRAKE = 4;
constexpr int P_RPM = 27, P_ANEMO = 26, P_LIM_PLUS = 32, P_LIM_MINUS = 33, P_PIN_OUT = 25;
constexpr int P_GATE_OPEN = 34, P_GATE_SHUT = 35, P_SPOOL = 36, P_RESET = 39;
constexpr int P_SDA = 21, P_SCL = 22;
#else
#error "No pin map for this chip"
#endif
// Fit 10k to 3.3 V on the gate, spool and reset inputs: 34-39 on the classic ESP32 have no pull-up.

// ---- calibrate these (README, commissioning) ----
constexpr float MAGNETS = 2;              // opposite each other, for balance
constexpr float ANEMO_MPS_PER_HZ = 0.667f;
constexpr float POT_CENTRE = 0.500f;      // wiper fraction with the cable untwisted
constexpr float POT_DEG_SPAN = 3600.0f / 4.0f;  // 10-turn pot through 4:1 chain
constexpr float VANE_ZERO = 0;            // reading with the vane pointing at the nose
constexpr float VANE_SIGN = 1;            // +1 if the reading rises as the wind moves clockwise
constexpr float BATT_SCALE = 11.0f;       // 100k / 10k divider
constexpr float MAGNET_HOLD = 0.5f;       // after latching; prove by test that it holds AND drops

constexpr uint8_t ADS = 0x48, VANE = 0x36;

struct Pulse { volatile uint32_t n, last; uint32_t minUs; };
Pulse rotor{0, 0, 5000}, anemo{0, 0, 4000};   // rejects bounce; 5 ms = 6000 rpm with 2 magnets
portMUX_TYPE mux = portMUX_INITIALIZER_UNLOCKED;
void IRAM_ATTR onPulse(void* a) {
  Pulse* p = static_cast<Pulse*>(a);
  const uint32_t now = micros();
  portENTER_CRITICAL_ISR(&mux);
  if (now - p->last >= p->minUs) { p->last = now; p->n = p->n + 1; }
  portEXIT_CRITICAL_ISR(&mux);
}
struct Rate {
  uint32_t n = 0, t = 0; float hz = 0;
  float update(Pulse& p) {
    portENTER_CRITICAL(&mux); const uint32_t n1 = p.n, t1 = p.last; portEXIT_CRITICAL(&mux);
    if (n1 != n) { if (t1 != t) hz = (n1 - n) * 1e6f / (t1 - t); n = n1; t = t1; }
    else if (micros() - t > 2000000UL) hz = 0;
    return hz;
  }
};
Rate rotorRate, anemoRate;
Controller ctl;

bool rd(uint8_t dev, uint8_t reg, uint8_t* b, uint8_t len) {
  Wire.beginTransmission(dev); Wire.write(reg);
  if (Wire.endTransmission(false) != 0 || Wire.requestFrom(dev, len) != len) return false;
  for (uint8_t i = 0; i < len; i++) b[i] = Wire.read();
  return true;
}
bool ads(uint8_t ch, float& volts) {           // single shot, +-4.096 V, 860 SPS
  const uint16_t c = 0x8000 | ((4 + ch) << 12) | (1 << 9) | (1 << 8) | (7 << 5) | 3;
  Wire.beginTransmission(ADS); Wire.write(1); Wire.write(c >> 8); Wire.write(c & 0xFF);
  if (Wire.endTransmission() != 0) return false;
  delay(2);
  uint8_t b[2];
  for (int i = 0; i < 5; i++) {
    if (!rd(ADS, 1, b, 2)) return false;
    if (b[0] & 0x80) { if (!rd(ADS, 0, b, 2)) return false; volts = int16_t(b[0] << 8 | b[1]) * 0.000125f; return true; }
    delay(1);
  }
  return false;
}
bool vane(float& deg) {                        // AS5600
  uint8_t b[2];
  if (!rd(VANE, 0x0B, b, 1) || !(b[0] & 0x20)) return false;   // magnet present?
  if (!rd(VANE, 0x0C, b, 2)) return false;
  deg = wrap180(VANE_SIGN * (((b[0] & 0x0F) << 8 | b[1]) * 360.0f / 4096.0f - VANE_ZERO));
  return true;
}
void motor(int pwm, int dir, float v) {
  digitalWrite(dir, v < 0); analogWrite(pwm, int(constrain(fabsf(v), 0.0f, 1.0f) * 255));
}

// Sends status to the base station. Runs on the other core from loop(), and loop() never waits for it.
// Listens for nothing: no network traffic can reach the controller.
#ifdef WIFI_SSID
QueueHandle_t telemetryQ = nullptr;
void radioTask(void*) {
  WiFiUDP udp; Telemetry t; uint32_t lastUp = millis();
  WiFi.persistent(false); WiFi.mode(WIFI_STA); WiFi.setHostname("windlens-head");
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  for (;;) {
    xQueueReceive(telemetryQ, &t, portMAX_DELAY);
    if (WiFi.status() == WL_CONNECTED) {
      lastUp = millis();
      if (udp.beginPacket(WiFi.broadcastIP(), TELEMETRY_PORT)) { udp.write(reinterpret_cast<uint8_t*>(&t), sizeof t); udp.endPacket(); }
    } else if (millis() - lastUp > 30000) {
      lastUp = millis(); WiFi.disconnect(); WiFi.begin(WIFI_SSID, WIFI_PASS);
    }
  }
}
#endif

void setup() {
  for (int p : {P_YAW_PWM, P_YAW_DIR, P_WINCH_PWM, P_WINCH_DIR, P_MAGNET, P_PIN, P_BRAKE}) { pinMode(p, OUTPUT); digitalWrite(p, LOW); }
  for (int p : {P_RPM, P_ANEMO, P_LIM_PLUS, P_LIM_MINUS, P_PIN_OUT}) pinMode(p, INPUT_PULLUP);
  for (int p : {P_GATE_OPEN, P_GATE_SHUT, P_SPOOL, P_RESET}) pinMode(p, INPUT);
  Serial.begin(115200);
  Wire.begin(P_SDA, P_SCL, 100000); Wire.setTimeOut(20);
  attachInterruptArg(P_RPM, onPulse, &rotor, FALLING);
  attachInterruptArg(P_ANEMO, onPulse, &anemo, FALLING);
#if ESP_ARDUINO_VERSION_MAJOR >= 3
  const esp_task_wdt_config_t w = {.timeout_ms = 2000, .idle_core_mask = 0, .trigger_panic = true};
  if (esp_task_wdt_reconfigure(&w) != ESP_OK) esp_task_wdt_init(&w);
#else
  esp_task_wdt_init(2, true);
#endif
  esp_task_wdt_add(nullptr);
#ifdef WIFI_SSID
  telemetryQ = xQueueCreate(1, sizeof(Telemetry));
  if (telemetryQ) xTaskCreatePinnedToCore(radioTask, "radio", 6144, nullptr, 1, nullptr, 0);
#endif
}

void loop() {
  static uint32_t last = millis(), report = 0;
  static int vaneBad = 0, adsBad = 0;
  static Inputs in;
  const uint32_t now = millis();
  if (now - last < 50) { delay(1); return; }
  const float dt = (now - last) / 1000.0f; last = now;

  in.rpm = rotorRate.update(rotor) * 60 / MAGNETS;
  in.wind = anemoRate.update(anemo) * ANEMO_MPS_PER_HZ;
  // Ride through a few bad reads, then report the sensor dead.
  vaneBad = vane(in.vane) ? 0 : vaneBad + 1; in.vaneOk = vaneBad < 10;
  float wiper, ref, b;
  if (ads(0, wiper) && ads(1, ref) && ads(2, b) && ref > 2.5f) {
    adsBad = 0; in.yaw = (wiper / ref - POT_CENTRE) * POT_DEG_SPAN; in.batt = b * BATT_SCALE;
  } else adsBad++;
  in.yawOk = in.battOk = adsBad < 10;
  // Limits are normally-closed to ground, so a broken wire reads as tripped. The rest close when true.
  in.limitPlus = digitalRead(P_LIM_PLUS); in.limitMinus = digitalRead(P_LIM_MINUS);
  in.pinOut = !digitalRead(P_PIN_OUT);
  in.gateOpen = !digitalRead(P_GATE_OPEN); in.gateClosed = !digitalRead(P_GATE_SHUT);
  in.spoolHome = !digitalRead(P_SPOOL); in.reset = !digitalRead(P_RESET);

  const Outputs o = ctl.step(in, dt);
  digitalWrite(P_BRAKE, o.brakeRelease);
  digitalWrite(P_PIN, o.pinRelease);
  analogWrite(P_MAGNET, !o.gateHold ? 0 : (ctl.state == State::RUN || ctl.state == State::CALM) ? int(MAGNET_HOLD * 255) : 255);
  motor(P_YAW_PWM, P_YAW_DIR, o.yaw);
  motor(P_WINCH_PWM, P_WINCH_DIR, o.winch);
  esp_task_wdt_reset();

  if (now - report >= 1000) {
    report = now;
#ifdef WIFI_SSID
    Telemetry t;
    t.state = uint8_t(ctl.state); t.fault = uint8_t(ctl.fault); t.uptime = now / 1000;
    t.flags = (in.gateOpen ? F_GATE_OPEN : 0) | (in.gateClosed ? F_GATE_SHUT : 0) |
              (o.brakeRelease ? F_ROTOR_FREE : 0) | (in.pinOut ? F_PIN_OUT : 0);
    t.rpm = in.rpm; t.wind = ctl.windAvg; t.yaw = in.yaw; t.vane = in.vane; t.batt = in.batt;
    if (telemetryQ) xQueueOverwrite(telemetryQ, &t);
#endif
    Serial.printf("{\"state\":%d,\"fault\":%d,\"rpm\":%.0f,\"wind\":%.1f,\"yaw\":%.0f,\"vane\":%.0f,\"target\":%.0f,\"batt\":%.2f,"
                  "\"pinOut\":%d,\"gateOpen\":%d,\"gateShut\":%d,\"spool\":%d}\n",
                  int(ctl.state), int(ctl.fault), in.rpm, in.wind, in.yaw, in.vane, ctl.target, in.batt,
                  in.pinOut, in.gateOpen, in.gateClosed, in.spoolHome);
  }
}
