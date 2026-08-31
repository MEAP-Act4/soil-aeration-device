# Project #4 — Soil Aeration Device

Companion **Flutter** app + **Arduino Uno** firmware for an automated, timer-controlled
soil aerator. Vibrating rods loosen compacted topsoil shortly before irrigation so water
and oxygen reach the root zone, preventing pooling, runoff and anaerobic conditions.

## App screens (from the proposal)

| Screen | File | What it does |
|--------|------|--------------|
| Plant Profile & Soil Setup | `lib/screens/profile_screen.dart` | Species, soil compactness/type, irrigation frequency |
| Home Dashboard | `lib/screens/home_screen.dart` | Live status, next-cycle countdown, battery/solar, **Aerate Now** |
| Timer & Schedule Configuration | `lib/screens/schedule_screen.dart` | Duration, pre-watering lead time, watering times |
| Soil Health & Activity Logs | `lib/screens/logs_screen.dart` | Historical aeration cycles |
| Device Settings & Threshold | `lib/screens/settings_screen.dart` | Vibration intensity, battery alerts, auto-pause |
| Device Pairing | `lib/screens/pairing_screen.dart` | Connect the controller |

## Run the app (mock mode — no hardware)

```bash
cd flutter_app
flutter pub get
flutter run
```

The simulated controller counts down and auto-runs cycles; the **Aerate Now** button starts
a manual cycle and every completed cycle is written to the activity log. (Countdown timings
are compressed for the demo.)

## Hardware (Arduino Uno)

| Component | Uno pin |
|-----------|---------|
| L298N ENA (PWM intensity) | D9 |
| L298N IN1 / IN2 | D6 / D5 |
| HC-05 TXD → Uno RX | D10 |
| HC-05 RXD ← Uno TX | D11 (divider) |
| DS3231 RTC (I2C) | A4/SDA, A5/SCL |
| Battery voltage divider | A0 |

**Libraries:** RTClib (Adafruit). Vibration motors / ERM units driven via the L298N from the
12V Li-ion pack (common ground with the Uno). Set the RTC once via the `rtc.adjust(...)` line.

## Serial protocol

**Uno → App** (1 Hz):
```json
{"t":"status","aerating":true,"bat":86,"solar":false,"next":42,"intensity":70}
```

**App → Uno:** `AERATE:ON` · `AERATE:OFF` · `DUR:<sec>` · `INTENSITY:<0..100>` · `LEAD:<min>`
