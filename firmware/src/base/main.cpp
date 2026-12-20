// WindLens base station, at the bottom of the mast: battery power sensor (INA226) and the web page.
// It only listens to the head. Nothing here can move or release anything on the turbine.
#include <Arduino.h>
#include <ESPmDNS.h>
#include <Preferences.h>
#include <WebServer.h>
#include <WiFi.h>
#include <WiFiUdp.h>
#include <Wire.h>
#include "station.h"

#ifndef WIFI_SSID
#warning "No Wi-Fi set: copy secrets.ini.example to secrets.ini. The web page will not be reachable."
#define WIFI_SSID ""
#define WIFI_PASS ""
#endif
#if CONFIG_IDF_TARGET_ESP32S3
constexpr int P_SDA = 8, P_SCL = 9;
#else
constexpr int P_SDA = 21, P_SCL = 22;
#endif
constexpr float SHUNT_OHMS = 0.075f / 50.0f;   // 50 A / 75 mV shunt. Trim against a clamp meter
constexpr uint8_t INA = 0x40;

extern const char INDEX_HTML[] asm("_binary_web_index_html_start");

Station st;
WebServer server(80);
WiFiUDP udp;
Preferences prefs;

bool readReg(uint8_t reg, uint16_t& v) {
  Wire.beginTransmission(INA); Wire.write(reg);
  if (Wire.endTransmission(false) != 0 || Wire.requestFrom(INA, uint8_t(2)) != 2) return false;
  v = Wire.read() << 8; v |= Wire.read();
  return true;
}
void readPower() {
  static bool configured = false;
  uint16_t id, shunt, bus;
  if (!configured) {                            // 64 averages of 1.1 ms: smooths the rectifier ripple
    Wire.beginTransmission(INA); Wire.write(0); Wire.write(0x47); Wire.write(0x27);
    configured = Wire.endTransmission() == 0 && readReg(0xFE, id) && id == 0x5449;
    st.sensorOk = false;                        // first conversion isn't ready yet
    return;
  }
  st.sensorOk = readReg(1, shunt) && readReg(2, bus);
  if (!st.sensorOk) { configured = false; return; }
  st.amps = int16_t(shunt) * 2.5e-6f / SHUNT_OHMS;   // + = charging
  st.volts = bus * 1.25e-3f;
}

void setup() {
  Serial.begin(115200);
  Wire.begin(P_SDA, P_SCL, 100000); Wire.setTimeOut(20);
  prefs.begin("windlens");
  st.totalWh = prefs.getDouble("wh", 0);
  WiFi.persistent(false); WiFi.mode(WIFI_STA); WiFi.setHostname("windlens");
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  server.on("/", HTTP_GET, [] { server.send_P(200, "text/html; charset=utf-8", INDEX_HTML); });
  server.on("/api/status", HTTP_GET, [] { server.sendHeader("Cache-Control", "no-store"); server.send(200, "application/json", st.statusJson().c_str()); });
  server.on("/api/history", HTTP_GET, [] {
    server.sendHeader("Cache-Control", "no-store");
    server.setContentLength(CONTENT_LENGTH_UNKNOWN);
    server.send(200, "application/json", "");
    st.historyJson([](const std::string& s) { server.sendContent(s.c_str(), s.size()); });
    server.sendContent("");
  });
  server.onNotFound([] { server.send(404, "text/plain", "Not found"); });
}

void loop() {
  static uint32_t second = millis(), lastUp = 0;
  static uint32_t hour = 0;
  static bool started = false;
  const bool up = WiFi.status() == WL_CONNECTED;
  if (up) {
    lastUp = millis();
    if (!started) {
      started = true;
      server.begin(); udp.begin(TELEMETRY_PORT);
      if (MDNS.begin("windlens")) MDNS.addService("http", "tcp", 80);
      Serial.printf("Page: http://windlens.local or http://%s\n", WiFi.localIP().toString().c_str());
    }
    server.handleClient();
    for (int i = 0; i < 4 && udp.parsePacket() > 0; i++) {
      uint8_t b[64]; const int n = udp.read(b, sizeof b); Telemetry t;
      if (n > 0 && parseTelemetry(b, n, t)) st.onHead(t);
    }
  } else if (millis() - lastUp > 30000) {
    lastUp = millis(); WiFi.disconnect(); WiFi.begin(WIFI_SSID, WIFI_PASS);
  }
  while (millis() - second >= 1000) {           // catches up if a slow client held the loop
    second += 1000;
    readPower(); st.tick();
    if (++hour >= 3600) { hour = 0; prefs.putDouble("wh", st.totalWh); }
  }
  delay(2);
}
