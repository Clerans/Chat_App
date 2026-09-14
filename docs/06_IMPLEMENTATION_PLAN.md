# Phased Engineering Implementation Plan — 06_IMPLEMENTATION_PLAN.md
**Project**: Premium Secure Realtime Communication Platform  
**Delivery Framework**: 11-Phase Disciplined Execution  
**Document Owner**: Senior Engineering & QA Team  

---

## Roadmap Overview

```
Phase 0: Deep Audit & Baseline (Completed)
Phase 1: Architecture, Auth & Security Hardening
Phase 2: Fintech Design System & Design Tokens
Phase 3: Auth UX Redesign (Email, Phone OTP, Google OAuth)
Phase 4: Core Messaging & Chat UX (Optimistic sending, Skeletons, Pagination)
Phase 5: Contacts, Profile & Settings Experience
Phase 6: Backend Production Hardening & CORS
Phase 7: Missing Production States (Empty, Error, Offline, Session Expired, 404)
Phase 8: Accessibility & Responsive Adaptation (375px - 1920px)
Phase 9: Automated Test Suite (Unit & Widget Tests)
Phase 10: Playwright MCP Verification & Browser Testing
Phase 11: Production Build & Deployment Validation
```

---

## Phase Details

### Phase 0: Audit and Baseline
- **Goal**: Full inspection of existing repositories, database schema, and test suite.
- **Tasks**: Inspect backend/frontend codebase, verify PostgreSQL connection, run analyzers and test suites.
- **Deliverables**: Audit report + Six source-of-truth documents.

### Phase 1: Architecture, Auth & Security Hardening
- **Goal**: Resolve all P0 authentication state ambiguities and route guard gaps.
- **Tasks**:
  - Implement full `AuthState` machine (`unknown`, `initializing`, `unauthenticated`, `authenticating`, `authenticated`, `emailVerificationRequired`, `sessionExpired`).
  - Introduce anti-accidental-registration protection during Phone login (`isNewUser` detection).
  - Connect centralized GoRouter redirect machine to Riverpod `authProvider`.
  - Fix Jest test timeout in `Backend/test/api.test.js`.

### Phase 2: Fintech Design System
- **Goal**: Complete design tokens and reusable component suite.
- **Tasks**:
  - Update `AppColors` with executive obsidian tokens, surface elevations, and semantic states.
  - Implement `PremiumButton`, `SecondaryButton`, `DestructiveButton`, `SocialAuthButton`.
  - Build `PremiumInput`, `PhoneCountryPicker` (with 🇱🇰 +94 default), `OtpCellInput`.
  - Build `MessageBubbleWidget` with precise radii and multi-state ticks.

### Phase 3: Auth UX Redesign
- **Goal**: Build executive, high-trust authentication screens.
- **Tasks**:
  - Redesign `LoginScreen` (tabbed Email/Phone + Google OAuth).
  - Redesign `RegisterScreen` with live password strength indicator and terms checkbox.
  - Upgrade `OTPScreen` with masked phone display, auto-paste, and 60s countdown.
  - Polish `EmailVerificationScreen` with live polling check.

### Phase 4: Core Messaging & Chat UX
- **Goal**: Ultra-responsive chat list and detail view.
- **Tasks**:
  - Redesign `HomeScreen` with search bar, unread badges, presence dots, and shimmer skeletons.
  - Polish `ChatScreen` with optimistic message insertion, retry CTA for failed messages, and media attachment sheet.
  - Refine cursor-based pagination `(created_at, id)`.

### Phase 5: Contacts, Profile & Settings Experience
- **Goal**: Complete secondary feature flows.
- **Tasks**:
  - Upgrade `ContactsScreen` with grouped alphabetical list and search.
  - Upgrade `ProfileScreen` with avatar upload and display name editing.
  - Polish `SettingsScreen` with notification toggles and truthful security statements.
  - Polish `CallsScreen` with explicit preview information.

### Phase 6: Backend Production Hardening
- **Goal**: Secure server gateway and database optimization.
- **Tasks**:
  - Configure environment-driven CORS in Express and Socket.IO.
  - Verify rate limiting and security headers via Helmet.
  - Verify multipart MIME and file signature validation in Multer.

### Phase 7: Missing Production States & Edge Cases
- **Goal**: Complete all Category 01, 02, and 03 lifecycle pages from the 34-page audit checklist.
- **Tasks**:
  - Implement `EmptyStateWidget` and `ErrorStateWidget`.
  - Implement `OfflineBanner` for connectivity drops.
  - Implement `SessionExpiredDialog` with draft retention.

### Phase 8: Accessibility & Responsive Adaptation
- **Goal**: Multi-device support and WCAG 2.1 AA compliance.
- **Tasks**:
  - Enforce 48x48dp touch targets across all clickable widgets.
  - Verify responsive behavior across phone, tablet, and web viewports.

### Phase 9: Automated Testing
- **Goal**: 100% passing test suite across unit, widget, and API integration tests.
- **Tasks**:
  - Update frontend widget tests (`login_screen_test.dart`, `widget_test.dart`, `models_test.dart`).
  - Run `flutter test` and `npm test`.

### Phase 10: Playwright MCP Verification
- **Goal**: Rendered browser verification across multiple screen resolutions.
- **Tasks**:
  - Test login, registration, and chat navigation in browser via Playwright.
  - Verify responsive layouts at 390x844, 768x1024, and 1440x900.

### Phase 11: Final Build & Deployment Validation
- **Goal**: Production readiness sign-off.
- **Tasks**:
  - Run `flutter analyze` (0 errors).
  - Run backend and frontend builds.
  - Deliver final senior review.
