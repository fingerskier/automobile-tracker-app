# Auto Tracker - OBD2 Bluetooth Diagnostics

Flutter Android app that connects to ELM327 Bluetooth 5.1 OBD2 diagnostic readers for real-time vehicle data, trouble code scanning, and trip tracking.

## Features

- **Google Sign-In** authentication
- **ELM327 Bluetooth** connection (SPP/RFCOMM)
- **Real-time dashboard** — RPM, speed, coolant temp, engine load, throttle, battery voltage, fuel level, intake temp
- **DTC scanning** — Read and clear diagnostic trouble codes
- **Cloud sync** — All data persisted to backend API (Neon Postgres)
- **Vehicle management** — Track multiple vehicles with VIN, make/model/year

## Setup

### Prerequisites
- Flutter SDK >= 3.2
- Android device with Bluetooth
- ELM327 Bluetooth OBD2 adapter (paired in Android settings)
- Backend server running ([automobile_tracker](https://github.com/fingerskier/automobile_tracker))

### Configuration
1. Update `lib/services/api_service.dart` with your backend URL:
   ```dart
   static const String baseUrl = 'https://your-api.example.com';
   ```
2. Configure Google Sign-In:
   - Create an OAuth 2.0 Client ID in Google Cloud Console
   - Add your app's SHA-1 fingerprint
   - Download `google-services.json` to `android/app/`

### Build & Run
```bash
flutter pub get
flutter run
```

## Architecture

```
lib/
├── main.dart                 # App entry point with auth gate
├── models/                   # Data models (Vehicle, ObdReading, Dtc, User)
├── services/
│   ├── api_service.dart      # REST API client with JWT auth
│   ├── auth_service.dart     # Google Sign-In + token exchange
│   └── elm327_service.dart   # ELM327 Bluetooth OBD2 protocol
├── providers/
│   └── app_state.dart        # ChangeNotifier state management
├── screens/
│   ├── login_screen.dart     # Google Sign-In screen
│   ├── home_screen.dart      # Bottom nav shell
│   ├── vehicle_list_screen.dart
│   ├── bluetooth_screen.dart # Device scan & connect
│   ├── dashboard_screen.dart # Real-time gauges
│   └── dtc_screen.dart       # Trouble code viewer
└── widgets/
    └── gauge_card.dart       # Gauge display widget
```

## OBD2 PIDs Supported

| PID | Description | Unit |
|-----|-------------|------|
| 0C | Engine RPM | rpm |
| 0D | Vehicle Speed | km/h |
| 05 | Coolant Temperature | °C |
| 0F | Intake Air Temperature | °C |
| 04 | Engine Load | % |
| 11 | Throttle Position | % |
| 10 | MAF Air Flow | g/s |
| 0A | Fuel Pressure | kPa |
| 2F | Fuel Level | % |
| 42 | Battery Voltage | V |
| 0E | Timing Advance | ° |
| 5E | Fuel Rate | L/h |
