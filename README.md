# 🚨 SOS Location App

A life-saving Flutter application designed for personal safety. The app provides real-time location tracking, emergency SOS alerts, and quick access to emergency contacts, integrated with accessibility features like text-to-speech and haptic feedback.

## ✨ Features

- **Live Location Tracking**: Pinpoints your real-time location using device GPS (`geolocator`).
- **Interactive Maps**: View your exact location dynamically on an interactive map using OpenStreetMap (`flutter_map`).
- **One-Tap Emergency Alert**: Quickly launch phone calls and SMS to alert your emergency contacts in critical situations (`url_launcher`).
- **Audio & Haptic Feedback**: Receive audible text-to-speech alerts and vibration feedback confirming that emergency signals have been triggered.
- **Secure Preferences**: Stores critical emergency contact details locally on your device.

## 🛠️ Tech Stack & Packages

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **Geolocation**: `geolocator`, `latlong2`
- **Mapping**: `flutter_map`
- **Accessibility**: `flutter_tts`, `vibration`
- **Native Interactions**: `url_launcher`, `permission_handler`
- **Local Storage**: `shared_preferences`

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.11.4)
- Android Studio / Xcode for emulators
- A physical device (recommended for testing GPS, TTS, and vibration)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/akshat-dubey-03/SOS_LOCATION_APP.git
   cd SOS_LOCATION_APP
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

## 🔒 Permissions Required
To function optimally, the app requires the following permissions:
- **Location Permissions**: For tracking coordinates.
- **Phone/SMS Permissions**: To initiate emergency calls or messages.

## 🤝 Contributing
Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/akshat-dubey-03/SOS_LOCATION_APP/issues).

---
*Built with ❤️ to keep you safe.*
