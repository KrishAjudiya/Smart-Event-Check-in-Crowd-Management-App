# 📱 Smart Event Check-in & Crowd Management App

A production-ready, **offline-first** Flutter application for real-time event management with QR-based and manual check-in, capacity enforcement, and crowd analytics.

---

## ✨ Features

| Feature | Description |
|---|---|
| 📷 **QR Code Scanning** | Scan participant QR codes for instant check-in |
| ⌨️ **Manual Entry** | Enter participant ID and name directly |
| 🚫 **Duplicate Prevention** | Prevents the same participant from checking in twice |
| 🔢 **Capacity Limits** | Blocks check-ins when event is at full capacity |
| 📊 **Real-time Dashboard** | Live stats with animated crowd status gauge |
| 🔍 **Searchable Logs** | Filter participants by name or ID |
| 📥 **CSV Export** | Export full attendance log to CSV |
| 📡 **Offline-First** | Works fully without internet; data synced on reconnect |
| 🔄 **Event Reset** | Clear all data and start a new event |
| 🔦 **Torch Toggle** | Control camera torch during QR scanning |

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/         # AppColors, AppTheme
│   ├── database/          # Hive LocalDB setup
│   └── routing/           # GoRouter configuration
└── features/
    ├── event_setup/       # Event creation (domain + presentation)
    ├── check_in/          # QR + manual check-in (domain + presentation)
    ├── dashboard/         # Real-time stats (provider + UI)
    └── logs/              # Participant log + CSV export
```

**Pattern**: Feature-first Clean Architecture  
**State Management**: [Riverpod](https://riverpod.dev/) (`NotifierProvider`, `AsyncNotifierProvider`, `StreamProvider`)  
**Local Storage**: [Hive](https://pub.dev/packages/hive_flutter) (offline-first NoSQL)  
**Navigation**: [GoRouter](https://pub.dev/packages/go_router)

---

## 📦 Tech Stack

```yaml
flutter_riverpod: ^3.x     # State management
hive_flutter: ^1.x         # Offline local storage
mobile_scanner: ^6.x       # QR code scanning
go_router: ^14.x           # Navigation
google_fonts: ^6.x         # Inter typography
fl_chart: ^0.x             # Charts (dashboard)
csv: ^6.x                  # CSV generation
file_saver: ^0.x           # File export
intl: ^0.x                 # Date formatting
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x+)
- Dart SDK (3.x+)

### Setup
```bash
# 1. Clone the repo
git clone https://github.com/<your-username>/smart-event-app.git

# 2. Navigate into the project
cd smart-event-app

# 3. Install dependencies
flutter pub get

# 4. Run code generation (Hive adapters)
dart run build_runner build --delete-conflicting-outputs

# 5. Run the app
flutter run
```

---

## 📱 Screens

| Screen | Description |
|---|---|
| **Event Setup** | Create event with name, capacity, and date |
| **Dashboard** | Crowd status gauge, stats cards, recent check-ins |
| **Check-In** | QR scanner tab + manual entry tab |
| **Logs** | Searchable participant list with CSV export |

---

## 🧪 Edge Cases Handled

- ❌ **Duplicate entry** — hard blocked with error toast + haptic feedback
- 🈵 **Capacity full** — check-in rejected with clear message
- 📵 **Offline mode** — all reads/writes go to Hive; sync queue for cloud
- 🔳 **Invalid QR** — gracefully caught and shown as error

---

## 🏆 SIH-Ready Bonus Ideas

- 🤝 **P2P sync** via `nearby_connections` (multi-device, no internet)
- 📸 **Photo capture fallback** for manual check-ins
- 🗺️ **Zone heatmaps** for multi-checkpoint events
- 🔐 **JWT-signed QR codes** to prevent spoofing
- 🔒 **Hive AES encryption** for local data security

---

## 📄 License

MIT License — free to use, modify, and distribute.
