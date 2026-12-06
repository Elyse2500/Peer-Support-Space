![Peer Support Space Poster](docs/poster.png)

# Peer Support Space

An anonymous, safe health and wellbeing mobile application where young people can share struggles in topic rooms and receive compassionate support from trained peer listeners.

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-039BE5?style=for-the-badge&logo=Firebase&logoColor=white)](https://firebase.google.com)

## Demo

[![Watch the demo](https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=VIDEO_ID)

## Download

[Download the APK](https://github.com/Elyse2500/Peer-Support-Space/releases/latest)

## Features

- **100% Anonymous Identity**: Secure generated handles with zero real-identity exposure for psychological safety.
- **Topic Support Rooms**: Organized rooms for mental health, family, academics, and financial stress where users post struggles.
- **Trained Peer Listener Network**: Verified peer listeners manage unanswered posts and interact via dedicated listener dashboards.
- **Crisis Moderation & Escalation**: Real-time safety filters that block harmful content and immediately prompt crisis helpline support.
- **Real-Time Sync**: Powered by Cloud Firestore reactive streams for instant updates across user screens.

## Screenshots

<img src="screenshots/login.png" width="250"> <img src="screenshots/home.png" width="250">

## How it is built

- **Tech Stack**: Flutter (Dart) & Firebase (Authentication & Cloud Firestore)
- **State Management**: `Provider` package combined with reactive `StreamController` patterns.
- **Architecture & Folder Structure**:
  - `lib/models/`: Data models (`AppUser`, `TopicRoom`, `Post`, `Comment`)
  - `lib/repositories/`: Data access layer interfacing with Firestore and local/mock storage
  - `lib/providers/`: App-wide state management (`AppStateProvider`)
  - `lib/screens/`: UI screens (Auth, Home, Rooms, Posts, Listener Dashboards, Admin Logs)
  - `lib/widgets/`: Reusable widgets (Crisis Banner, Anonymous Avatars, etc.)

## Run it yourself

1. Clone the repository:
   ```bash
   git clone https://github.com/Elyse2500/Peer-Support-Space.git
   cd Peer-Support-Space
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app on your connected device or emulator:
   ```bash
   flutter run
   ```

## Author

- **Full Name**: [Your Full Name]
- **Student ID**: [Your Student ID]
- **Institution**: AUCA Innovation Center - Mobile Programming Capstone
