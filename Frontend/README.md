# ChatApp Flutter Frontend

A production-grade, full-featured mobile chat application built in Flutter with **Zero Feature Loss** migrated from the React Native frontend.

---

## 📱 Features

- **Authentication & Security**:
  - Email/Password login and account registration with auto-redirects.
  - OTP Verification screen with resend timer and 6-digit verification code input.
  - Persistent auth state using `flutter_secure_storage` & `shared_preferences`.
  - Automatic JWT attachment on all authenticated Dio HTTP requests.

- **Real-Time Messaging & Sockets**:
  - Socket.IO client integrated for live two-way events (`join_room`, `send_message`, `receive_message`, `typing`, `stop_typing`, `message_read`).
  - Active room messaging with dynamic scrolling, message state indicators, and auto-scroll to latest.
  - Real-time typing indicators in header and chat bubbles.
  - Media sharing with camera/gallery image picker, preview, and multipart upload (`/api/upload`).
  - Read receipts with live socket synchronization.

- **Conversations & Contacts**:
  - Conversation feed (`HomeScreen`) with real-time last message updates, unread badges, and live filter/search.
  - Contacts directory (`ContactsScreen`) with alphabetical grouping, instant search, and direct chat initiation.

- **Audio & Video Calling UI**:
  - Recent calls screen (`CallsScreen`) with incoming/outgoing/missed status badges.
  - Active call screen (`CallScreen`) with caller avatar glow, live call timer, mute toggle, video toggle, speaker toggle, and hang up action.

- **User Profile & Settings**:
  - Profile screen (`ProfileScreen`) with photo upload/change via camera or gallery, display name editing, bio editing, and email display.
  - Settings screen (`SettingsScreen`) with notification toggles, dark theme toggle, privacy, help/FAQ, terms, and secure logout.

- **Design System & Theme**:
  - Pixel-perfect dark theme aesthetic: `#0B141F` background, `#111C2A` surfaces, `#2F6BFF` accent, `#22C55E` success.
  - Custom rounded message pills, custom avatars with fallback initials and online presence indicators.
  - Smooth micro-animations, glassmorphism blur effects, and fluid transitions.

---

## 🏗️ Architecture & Folder Structure

The app follows Clean Feature-First Architecture powered by **Riverpod** for state management and **GoRouter** for declarative navigation:

```
flutter_frontend/
├── assets/
│   └── images/                # Copied brand assets & illustrations
├── lib/
│   ├── app/
│   │   ├── app.dart           # App entry widget & theme bindings
│   │   ├── routes.dart        # Declarative GoRouter routing & auth redirects
│   │   └── theme/
│   │       ├── app_colors.dart       # Dark theme color palette tokens
│   │       ├── app_icons.dart        # Clean icon definitions
│   │       ├── app_spacing.dart      # Standard paddings, margins & radiuses
│   │       ├── app_theme.dart        # ThemeData & input/button decorations
│   │       └── app_typography.dart   # Text styles & font weights
│   ├── core/
│   │   ├── constants/
│   │   │   └── api_constants.dart    # Base URLs, API endpoints, socket events
│   │   ├── network/
│   │   │   ├── api_client.dart       # Dio HTTP client with auth interceptor
│   │   │   └── socket_service.dart   # Socket.IO client manager
│   │   └── storage/
│   │       └── secure_storage_service.dart # Secure token & user cache
│   ├── features/
│   │   ├── auth/              # Login, Register, OTP, Splash, UserModel
│   │   ├── calls/             # Call history & active call screen
│   │   ├── chat/              # Home list, Chat room, MessageModel, ChatModel
│   │   ├── contacts/          # Contacts list, Alphabetical groupings
│   │   ├── navigation/        # Main bottom navigation tab bar
│   │   └── profile/           # User profile & Settings screens
│   ├── shared/
│   │   └── widgets/           # CustomAvatar, CustomButton, CustomInput, MessageBubble
│   └── main.dart              # Application bootstrap & ProviderScope
└── test/
    ├── unit/
    │   └── models_test.dart   # Comprehensive model JSON serialization tests
    ├── widget/
    │   └── login_screen_test.dart # Login UI interaction & widget test
    └── widget_test.dart       # App smoke test
```

---

## ⚙️ Backend Configuration

The Flutter app connects to the existing Node.js / PostgreSQL backend:
- Default API Base URL: `http://localhost:5001` (configurable for Android Emulator `10.0.2.2:5001` or physical LAN IP via [api_constants.dart](file:///d:/PROJECTS/chat-App/flutter_frontend/lib/core/constants/api_constants.dart)).
- Socket Base URL: Same host as API Base URL.

---

## 🚀 Running the App

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run Tests & Static Analysis
```bash
flutter analyze
flutter test
```

### 3. Launch Development Server
- **Android Emulator / Device**:
  ```bash
  flutter run -d emulator-5554
  # or target any running Android device:
  flutter run
  ```
- **iOS (macOS only)**:
  ```bash
  flutter run -d ios
  ```
- **Web / Chrome**:
  ```bash
  flutter run -d chrome
  ```
- **Windows Desktop**:
  ```bash
  flutter run -d windows
  ```
