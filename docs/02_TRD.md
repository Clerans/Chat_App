# Technical Requirements Document (TRD) — 02_TRD.md
**Project**: Premium Secure Realtime Communication Platform  
**Version**: 1.0.0-PROD  
**Document Owner**: Senior Engineering Team  

---

## 1. System Architecture & Topology

```mermaid
graph TD
    Client[Flutter Client - iOS / Android / Web]
    REST[Node.js / Express REST API :5001]
    WS[Socket.IO Realtime Gateway :5001]
    FBAuth[Firebase Authentication Service]
    FBAdmin[Firebase Admin SDK]
    DB[(PostgreSQL Database)]
    Disk[(Local / Cloud Media Storage)]

    Client -->|HTTPS Bearer Token| REST
    Client -->|WSS Auth Handshake| WS
    Client -->|OAuth / OTP SDK| FBAuth
    REST -->|Verify ID Token| FBAdmin
    WS -->|Verify Handshake Token| FBAdmin
    REST -->|SQL Queries / Pooling| DB
    WS -->|Presence & Event State| DB
    REST -->|File Uploads / Static| Disk
```

---

## 2. Technology Stack

### 2.1 Frontend Client
- **Framework**: Flutter 3.47+ (Dart SDK `^3.13.2`)
- **State Management**: `flutter_riverpod` (v3.4.x / StateNotifier & Ref)
- **Routing**: `go_router` (v18.0.x) with declarative authentication guards
- **HTTP Client**: `dio` (v5.11.x) with auto-attaching Bearer token interceptor and retry interceptor
- **Realtime WebSocket**: `socket_io_client` (v3.1.x) with automatic reconnection and ack callbacks
- **Secure Persistence**: `flutter_secure_storage` (v11.1.x) for cached credentials & `shared_preferences` (v2.5.x)
- **Identity & Auth**: `firebase_core`, `firebase_auth`, `google_sign_in`
- **Typography & Theme**: `google_fonts` (Inter / Outfit), Custom Token Design System

### 2.2 Backend Gateway & Services
- **Runtime**: Node.js (v24.x LTS), CommonJS
- **Web Framework**: Express (v5.2.x)
- **Realtime Layer**: `socket.io` (v4.8.x) with WebSocket/Polling transports
- **Security & Shielding**: `helmet` (v8.3.x), `express-rate-limit` (v8.7.x), `cors` (v2.8.x)
- **Database Driver**: `pg` (v8.18.x) with connection pooling and SSL support
- **Auth Verification**: `firebase-admin` (v14.4.x)
- **File Ingestion**: `multer` (v2.0.x) with MIME, file extension, and magic byte validation
- **Testing**: `jest` (v30.5.x), `supertest` (v7.2.x)

---

## 3. Directory & Module Conventions

### Frontend (`/Frontend/lib`)
```
lib/
├── app/
│   ├── app.dart               # MaterialApp entry with Theme & GoRouter
│   ├── routes.dart            # Centralized router & AuthState guards
│   └── theme/                 # AppColors, AppTypography, AppSpacing, AppTheme
├── core/
│   ├── constants/             # ApiConstants & Configuration
│   ├── network/               # ApiClient (Dio) & SocketService
│   └── storage/               # SecureStorageService
├── features/
│   ├── auth/                  # presentation, data/models, data/repositories
│   ├── chat/                  # presentation, data/models, data/repositories
│   ├── contacts/              # presentation, data/providers
│   ├── profile/               # presentation (Profile, Settings)
│   ├── calls/                 # presentation (Calls, Call Screen)
│   └── navigation/           # MainTabScreen (BottomBar & IndexedStack)
└── shared/
    └── widgets/               # PremiumButton, CustomInput, CustomAvatar, MessageBubble, etc.
```

### Backend (`/Backend/src`)
```
src/
├── config/
│   ├── db.js                  # PostgreSQL Pool configuration with SSL
│   └── firebase.js            # Firebase Admin SDK initialization
├── controllers/
│   ├── authController.js      # Sync, getCurrentUser, getUsers, updateProfile
│   ├── chatController.js      # 1-to-1 / Group chat creation and retrieval
│   └── messageController.js   # Message sending, pagination, read receipts
├── middleware/
│   ├── authMiddleware.js      # Bearer token verification & user provisioning
│   └── uploadMiddleware.js    # Multer disk/memory storage & MIME guard
├── routes/
│   ├── authRoutes.js
│   ├── chatRoutes.js
│   └── messageRoutes.js
├── socket/
│   └── socket.js              # Connection lifecycle, room ACL, typing, presence
└── server.js                  # Express pipeline, CORS, RateLimit, Error handling
```

---

## 4. Authentication Architecture & Token Lifecycle
1. **Client Identity**: The Flutter client authenticates directly against Firebase Auth (via Email/Password, Phone SMS OTP, or Google OAuth).
2. **Token Generation**: Firebase produces a short-lived cryptographically signed JWT (`IdToken`).
3. **Backend Exchange**: 
   - Every HTTP request carries `Authorization: Bearer <IdToken>`.
   - The `authMiddleware` verifies the token with `firebaseAdmin.auth().verifyIdToken()`.
   - The PostgreSQL `users` table is queried by `firebase_uid`. If not present, the user is automatically provisioned and cached in `req.user`.
4. **Socket Handshake**:
   - The WebSocket connection passes the `IdToken` in `socket.handshake.auth.token`.
   - Socket middleware verifies the token before allowing connection, attaching `socket.user`.

---

## 5. Environment Variables & Configuration

### Backend (`Backend/.env`)
| Variable | Description | Example / Required |
|---|---|---|
| `PORT` | API Server listen port | `5001` |
| `DATABASE_URL` | PostgreSQL connection URI | `postgresql://user:pass@host:5432/db` |
| `DB_SSL` | Enable SSL for PostgreSQL | `true` |
| `FIREBASE_PROJECT_ID` | Firebase Project ID | `chatapp-ea94b` |
| `FIREBASE_CLIENT_EMAIL` | Service account email | `firebase-adminsdk@...` |
| `FIREBASE_PRIVATE_KEY` | PEM encoded private key | `"-----BEGIN PRIVATE KEY-----\n..."` |
| `ALLOWED_ORIGINS` | Comma-separated CORS origins | `http://localhost:3000,http://localhost:5173` |

### Frontend Constants (`Frontend/lib/core/constants/api_constants.dart`)
| Constant | Default Development | Production Config |
|---|---|---|
| `baseUrl` | `http://10.0.2.2:5001` (Android) / `http://localhost:5001` (Web/iOS) | Configurable via String.fromEnvironment |
| `socketUrl` | Same as `baseUrl` | Secure WSS Gateway |

---

## 6. Error Handling & Logging Strategy
- **Standardized API Response**:
  ```json
  {
    "success": false,
    "error": {
      "code": "RESOURCE_NOT_FOUND",
      "message": "Human readable message"
    }
  }
  ```
- **Logging Sanitization**: Sensitive data (passwords, tokens, OTP codes, raw authorization headers) are strictly redacted before logging.
