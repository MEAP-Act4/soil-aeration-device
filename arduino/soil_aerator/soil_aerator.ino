/*
 * Soil Aeration Device  —  Arduino Uno firmware
 * ----------------------------------------------
 * Runs timer-controlled micro-vibration cycles through soil-embedded rods to
 * loosen compacted topsoil before irrigation. A DS3231 RTC keeps the watering
 * schedule even offline; the app configures duration, intensity and lead time
 * and can trigger a manual "Aerate Now". Vibration motors are driven through an
 * L298N / MOSFET module with PWM intensity control. Status JSON streams to the
 * companion Flutter app over an HC-05 Bluetooth module.
 *
 * PROTOCOL
 *   Uno -> App  (once per second, newline-terminated JSON):
 *     {"t":"status","aerating":true,"bat":86,"solar":false,"next":42,"intensity":70}
 *   App -> Uno  (commands):
 *     AERATE:ON   AERATE:OFF   DUR:120   INTENSITY:70   LEAD:10
 *
 * WIRING (Arduino Uno)
 *   L298N ENA (PWM)  -> D9      IN1 -> D6   IN2 -> D5   (vibration motors)
 *   HC-05 TXD -> D10 (SoftwareSerial RX)   RXD <- D11 (via divider)
 *   DS3231 RTC (I2C) -> A4/SDA, A5/SCL
 *   Battery voltage divider -> A0  (for battery %)
 *   Motors + L298N powered from the 12V Li-ion pack; common GND with the Uno.
 *
 * LIBRARIES
 *   RTClib (Adafruit)
 */

#include <SoftwareSerial.h>
#include <Wire.h>
#include <RTClib.h>

const uint8_t PIN_ENA = 9;  // PWM intensity
const uint8_t PIN_IN1 = 6;
const uint8_t PIN_IN2 = 5;
const uint8_t PIN_BT_RX = 10;
const uint8_t PIN_BT_TX = 11;
const uint8_t PIN_VBAT  = A0;

SoftwareSerial bt(PIN_BT_RX, PIN_BT_TX);
RTC_DS3231 rtc;

int  durationSec = 120;
int  intensityPct = 70;
int  leadMinutes = 10;

bool aerating = false;
unsigned long runEndMs = 0;
unsigned long lastReport = 0;

// Demo watering schedule (hour,minute). Aeration starts leadMinutes before.
struct WaterTime { uint8_t h; uint8_t m; };
WaterTime waterTimes[] = {{6, 0}, {17, 0}};
const uint8_t nWater = 2;
int lastTriggeredMinute = -1;

void setup() {
  Serial.begin(9600);
  bt.begin(9600);
  pinMode(PIN_ENA, OUTPUT);
  pinMode(PIN_IN1, OUTPUT);
  pinMode(PIN_IN2, OUTPUT);
  stopMotors();

  Wire.begin();
  rtc.begin();
  // rtc.adjust(DateTime(F(__DATE__), F(__TIME__))); // set once

  lastReport = millis();
}

void loop() {
  handleApp();
  checkSchedule();

  if (aerating && millis() >= runEndMs) stopAeration();

  if (millis() - lastReport >= 1000) {
    lastReport = millis();
    report();
  }
}

void checkSchedule() {
  DateTime now = rtc.now();
  int minuteOfDay = now.hour() * 60 + now.minute();
  for (uint8_t i = 0; i < nWater; i++) {
    int waterMin = waterTimes[i].h * 60 + waterTimes[i].m;
    int startMin = waterMin - leadMinutes;
    if (minuteOfDay == startMin && lastTriggeredMinute != minuteOfDay) {
      lastTriggeredMinute = minuteOfDay;
      startAeration(durationSec);
    }
  }
}

void startAeration(int seconds) {
  aerating = true;
  runEndMs = millis() + (unsigned long)seconds * 1000UL;
  int pwm = map(intensityPct, 0, 100, 0, 255);
  analogWrite(PIN_ENA, pwm);
  digitalWrite(PIN_IN1, HIGH);
  digitalWrite(PIN_IN2, LOW);
}

void stopAeration() {
  aerating = false;
  stopMotors();
}

void stopMotors() {
  analogWrite(PIN_ENA, 0);
  digitalWrite(PIN_IN1, LOW);
  digitalWrite(PIN_IN2, LOW);
}

int readBatteryPct() {
  // Map divider reading to a rough percentage (calibrate for your pack).
  int raw = analogRead(PIN_VBAT);
  return constrain(map(raw, 620, 860, 0, 100), 0, 100);
}

void report() {
  int secsLeft = aerating ? (int)((runEndMs - millis()) / 1000) : nextCycleSeconds();
  String line = String("{\"t\":\"status\",\"aerating\":") + (aerating ? "true" : "false") +
                ",\"bat\":" + readBatteryPct() +
                ",\"solar\":" + (aerating ? "false" : "true") +
                ",\"next\":" + secsLeft +
                ",\"intensity\":" + intensityPct + "}";
  Serial.println(line);
  bt.println(line);
}

int nextCycleSeconds() {
  DateTime now = rtc.now();
  int minuteOfDay = now.hour() * 60 + now.minute();
  int best = 24 * 60;
  for (uint8_t i = 0; i < nWater; i++) {
    int startMin = waterTimes[i].h * 60 + waterTimes[i].m - leadMinutes;
    int diff = startMin - minuteOfDay;
    if (diff < 0) diff += 24 * 60;
    if (diff < best) best = diff;
  }
  return best * 60 - now.second();
}

void handleApp() {
  static String buf;
  while (bt.available()) {
    char c = bt.read();
    if (c == '\n') { applyCommand(buf); buf = ""; }
    else if (c != '\r') buf += c;
  }
}

void applyCommand(String cmd) {
  cmd.trim();
  cmd.toUpperCase();
  if (cmd == "AERATE:ON") startAeration(durationSec);
  else if (cmd == "AERATE:OFF") stopAeration();
  else if (cmd.startsWith("DUR:")) durationSec = cmd.substring(4).toInt();
  else if (cmd.startsWith("LEAD:")) leadMinutes = cmd.substring(5).toInt();
  else if (cmd.startsWith("INTENSITY:")) {
    intensityPct = cmd.substring(10).toInt();
    if (aerating) analogWrite(PIN_ENA, map(intensityPct, 0, 100, 0, 255));
  }
}
