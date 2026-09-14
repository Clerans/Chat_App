# Application Navigation & State Flow Map — 03_APP_FLOW.md
**Project**: Premium Secure Realtime Communication Platform  
**Version**: 1.0.0-PROD  
**Document Owner**: Senior UX Architect & Product Designer  

---

## 1. Authentication State Machine

```mermaid
stateDiagram-v2
    [*] --> Initializing
    Initializing --> Unauthenticated: No cached token / Guest
    Initializing --> Authenticated: Valid token & verified
    Initializing --> EmailVerificationRequired: Email unverified
    Initializing --> SessionExpired: Expired token / 401

    Unauthenticated --> Authenticating: Submit Login / Register
    Authenticating --> PhoneOtpPending: Phone number submitted
    PhoneOtpPending --> Authenticated: Correct 6-digit code
    PhoneOtpPending --> Unauthenticated: OTP cancelled / Failed

    Authenticating --> EmailVerificationRequired: Registered via Email
    EmailVerificationRequired --> Authenticated: Verification Link Clicked
    
    Authenticating --> Authenticated: Google OAuth Success / Password Valid
    Authenticated --> SessionExpired: Token Revocation / 401
    Authenticated --> Unauthenticated: User signs out
    SessionExpired --> Authenticating: Re-login
```

---

## 2. Complete Screen & Route Matrix

### 2.1 Authentication & Onboarding
| Route | Screen Name | Access Guard | Primary Actions |
|---|---|---|---|
| `/splash` | Splash Screen | Public | App bootstrap, token verification, route redirection |
| `/login` | Login Screen | Guest Only | Email login, Phone number OTP request, Google OAuth |
| `/register` | Register Screen | Guest Only | Full Name, Email/Password or Phone registration, Terms acceptance |
| `/otp` | OTP Verification | Guest Only | 6-digit cell input, 60s resend timer, auto-paste verification |
| `/email-verify` | Email Verification | Authenticated (Unverified) | Resend link, Check status, Return to login |
| `/forgot-password` | Password Reset | Guest Only | Email input, reset email dispatch |

### 2.2 Core Application (Main Tabs)
| Route | Screen Name | Tab Index | Purpose |
|---|---|---|---|
| `/home` (Tab 0) | Chats List | 0 | Conversation feed, search, unread badges, presence, skeleton loader |
| `/calls` (Tab 1) | Calls List | 1 | Call log history, P2P calling preview banner, initiate audio/video |
| `/contacts` (Tab 2) | Contacts Directory | 2 | Alphabetical directory of users, search, direct message creation |
| `/profile` (Tab 3) | Profile Screen | 3 | Avatar editor, display name modification, identity info, logout |

### 2.3 Secondary & Detail Screens
| Route | Screen Name | Access Guard | Purpose |
|---|---|---|---|
| `/chat` | Chat Detail | Chat Member | Timeline, optimistic messages, media picker, typing indicator |
| `/call` | Call Active Screen | Call Participant | Audio/video call UI with mute, speaker, end call |
| `/settings` | Settings & Privacy | Authenticated | Push notifications, theme switcher, encryption statement, about dialog |
| `/session-expired` | Session Expired Modal | Expired Session | Informs user of timeout, preserves draft, prompts re-auth |

---

## 3. Production-Grade Lifecycle & UX States (34-Page Audit Checklist Alignment)

### 3.1 UX & Failure States (Category 03)
1. **Empty States**:
   - `No Chats Yet`: "No conversations started yet. Connect with someone from your contacts." ➔ `[View Contacts]` CTA.
   - `No Search Results`: "No conversations or messages matching '{query}'" ➔ `[Clear Search]` CTA.
   - `No Contacts`: "No other members found in the network."
2. **Error States**:
   - `Network Unavailable`: Full banner and inline state with retry callback.
   - `Message Send Failed`: Visual danger state with direct one-tap retry.
   - `Invalid OTP Code`: Inline shake animation and clear error message.
3. **Session Expired**: Dedicated modal preserving message draft and restoring conversation context on re-login.
4. **Maintenance / Server Down**: Graceful banner informing the user of backend maintenance.

### 3.2 Customer Lifecycle & Security Pages (Category 01 & 02)
- **Terms of Service & Privacy Policy**: Accessible during registration and inside Settings.
- **Account Deletion / Logout Confirmation**: Modal dialog preventing accidental data erasure.
- **Verification Badges**: Truthful "Encrypted Connection" badges avoiding misleading E2EE claims.

---

## 4. User Journey Walkthroughs

### Journey 1: Email Registration & Verification
1. User taps "Sign Up" on `/login` ➔ Navigates to `/register`.
2. Selects "Email" tab, fills Name, Email, Password, Confirms Password, accepts Terms.
3. Taps "Create Account".
4. Firebase creates user, sends verification email, backend provisions user record.
5. User lands on `/email-verify` with email displayed.
6. User clicks link in email ➔ Taps "I've Verified My Email" ➔ Navigates to `/home`.

### Journey 2: Phone Login (Strict Anti-Accidental-Registration)
1. User enters phone number on `/login` (e.g., `+94 77 123 4567`).
2. Taps "Send Verification Code" ➔ Navigates to `/otp`.
3. User enters 6-digit SMS code.
4. Firebase verifies credential:
   - **If existing user**: Session established ➔ User navigates to `/home`.
   - **If new user on Login flow**: System detects `isNewUser == true`, terminates session, displays: *"No account exists for this phone number. Please create an account first."* ➔ Redirects to Register.

### Journey 3: Direct Messaging & Real-time Flow
1. User opens Contacts tab (`/contacts`) ➔ Taps "Message" next to Alice.
2. System calls `POST /api/chats` (idempotent, returns existing or creates new).
3. Navigates to `/chat` with `chatId`.
4. Types message and hits send:
   - Message is optimistically rendered immediately with clock icon (`sending`).
   - REST and Socket gateways persist message and broadcast to `chat_{id}`.
   - Receiver receives message in real time, emits `mark_read`.
   - Sender UI updates clock icon to double blue ticks (`read`).
