# Mental Zen

A Flutter + Firebase mental wellness app for mood tracking, journaling, and insights.

## Features
- Mood logging
- Journal entries with sentiment analysis
- Analytics and insights
- Custom reminders
- Firebase backend

## Setup

### Prerequisites
- Flutter SDK
- Firebase CLI
- Node.js (for Firebase CLI)

### Firebase Setup (Terminal Only)

1. Install Firebase CLI:
```bash
npm install -g firebase-tools
firebase login
```

2. Initialize Firebase:
```bash
firebase init
```

3. Add FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

4. Install dependencies:
```bash
flutter pub get
```

### Run
```bash
flutter run
```

## Folder Structure
```
lib/
  screens/       - UI screens
  services/      - Backend services
  models/        - Data models
assets/
  firebase/      - Firebase config files
```

## Development Timeline
- Week 1: Firebase setup, Auth, Navigation
- Week 2: Mood/Journal CRUD, Firestore integration
- Week 3: Analytics, Notifications, Animations
- Week 4: Testing, Optimization, Documentation
