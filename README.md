# Peer Support Space 🛡️💬

[![App Demo on YouTube](https://img.shields.io/badge/YouTube-Watch%20Demo-red?style=for-the-badge&logo=youtube)](https://www.youtube.com/watch?v=YOUR_VIDEO_ID_HERE)

## Project Poster

![Peer Support Space Poster](docs/poster.png)

---

## Overview

**Peer Support Space** is an anonymous, safe health and wellbeing mobile application where young people can say "I am not okay", share struggles in topic rooms, and receive compassionate support from trained peer listeners. 

### Key Highlights
- **100% Anonymous Identity**: Users interact via secure generated handles with zero real-identity exposure.
- **AI Moderation & Crisis Escalation**: Every post and reply is analyzed in real-time. Harmful content is blocked, and crisis language immediately opens emergency helpline support.
- **Trained Peer Listener Network**: Verified listeners manage an unanswered posts queue and view answered post dashboards.
- **Cloud Storage & Live Updates**: Powered by Firebase Auth and Cloud Firestore with reactive streams for real-time synchronization.

---

## Core Requirements Checklist

- [x] **Accounts**: Anonymous & Firebase Auth sign-in / sign-up / log-out with strict permission rules.
- [x] **Cloud Storage**: Firestore-ready models and reactive repository supporting creation, reading, updating, and deletion.
- [x] **Live Updates**: Reactive streams (`StreamController` / Firestore snapshots) ensuring real-time UI updates across screens without manual refresh.
- [x] **Validated Input**: Form validation across post creation, listener verification, and user inputs with descriptive error messages.
- [x] **Loading, Error & Empty States**: Spinners, retry error handling, and friendly empty states on all data-loading screens.
- [x] **State Management**: App-wide state sharing implemented with `Provider` and reactive streams.
- [x] **Custom UI / Figma Design**: Clean, accessible Material 3 design tailored for mental health support.
- [x] **Finished Product & Documentation**: APK, real Git commits, and comprehensive README with poster and YouTube demo video.

---

## Getting Started

1. Clone the repository.
2. Ensure Flutter SDK (^3.13.5) is installed.
3. Run `flutter pub get` to fetch dependencies (including `provider`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `url_launcher`).
4. Run `flutter run` on your connected device or emulator.
