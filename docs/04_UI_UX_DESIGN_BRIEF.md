# UI/UX Design Brief & Design System — 04_UI_UX_DESIGN_BRIEF.md
**Project**: Premium Secure Realtime Communication Platform  
**Design Aesthetic**: Fintech-Inspired Precision & Executive Trust  
**Document Owner**: Senior UI/UX & Product Designer  

---

## 1. Visual Design Philosophy
The design system delivers an aesthetic of **uncompromising security, executive polish, and structural clarity**. 
- **Restrained Color Palette**: Deep obsidian backdrops paired with crisp electric cobalt accents.
- **Strict Hierarchy**: High contrast headings, subtle metadata labels, and sharp 1px borders for architectural depth.
- **Zero Gimmicks**: Elimination of fuzzy over-glows, heavy blurry drop shadows, and gaudy neon accents.
- **Tactile Micro-Feedback**: Subtle scale down on tap (0.98), instant input border shifts, and smooth 200ms ease-out state transitions.

---

## 2. Design Tokens

### 2.1 Color Tokens
```dart
class AppColors {
  // Dark Theme (Default Executive Obsidian)
  static const Color darkBackground      = Color(0xFF0B141F); // Canvas
  static const Color darkSurface         = Color(0xFF151E29); // Card / Sheet
  static const Color darkSurfaceElevated = Color(0xFF1C2736); // Modals / Popovers
  static const Color darkPrimary         = Color(0xFF2F6BFF); // Electric Cobalt
  static const Color darkPrimaryStrong   = Color(0xFF1E52D8); // Pressed
  static const Color darkSecondary       = Color(0xFF2563EB); // Secondary
  static const Color darkText            = Color(0xFFFFFFFF); // High-emphasis
  static const Color darkTextSecondary   = Color(0xFF94A3B8); // Medium-emphasis
  static const Color darkTextMuted       = Color(0xFF64748B); // Low-emphasis / hints
  static const Color darkBorder          = Color(0xFF1E293B); // 1px borders
  static const Color darkInputBackground = Color(0xFF151E29); // Inputs
  static const Color darkBubbleSent      = Color(0xFF2F6BFF); // Outgoing bubble
  static const Color darkBubbleReceived  = Color(0xFF192330); // Incoming bubble
  
  // Semantic System Colors
  static const Color success             = Color(0xFF10B981); // Emerald
  static const Color danger              = Color(0xFFEF4444); // Crimson
  static const Color warning             = Color(0xFFF59E0B); // Amber
  static const Color info                = Color(0xFF38BDF8); // Sky
  static const Color readTick            = Color(0xFF38BDF8); // Read receipt double check
}
```

### 2.2 Typography Scale (Inter / Outfit via Google Fonts)
| Token | Font Size | Line Height | Weight | Tracking | Usage |
|---|---|---|---|---|---|
| `Display` | 32px | 38px | Bold (700) | -0.5px | Splash / Hero headings |
| `Heading` | 24px | 30px | Bold (700) | -0.3px | Screen Titles (Chats, Contacts) |
| `Title` | 18px | 24px | SemiBold (600) | 0.0px | Section Headers, Modal Titles |
| `Body` | 15px | 22px | Regular (400) | 0.1px | Messages, Form Inputs, Paragraphs |
| `Label` | 13px | 18px | Medium (500) | 0.2px | Buttons, Input Labels, Badges |
| `Caption` | 11px | 14px | Regular (400) | 0.3px | Timestamps, Status Subtitles |

### 2.3 Spacing Scale
```dart
class AppSpacing {
  static const double xs  = 4.0;
  static const double s   = 8.0;
  static const double m   = 12.0;
  static const double l   = 16.0;
  static const double xl  = 24.0;
  static const double xxl = 32.0;
  static const double xxxl= 48.0;
  
  // Corner Radii
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusPill = 999.0;
}
```

---

## 3. Reusable Component Specifications

### 3.1 Buttons
- **`PremiumButton`**: Full-width primary CTA with height 52dp, radius 14dp, subtle 0.98 active scale animation, and spinner state.
- **`SecondaryButton`**: Dark surface background with 1px border (`#1E293B`) and white text.
- **`DestructiveButton`**: Crimson accent with 12% opacity tint and bold text.
- **`SocialAuthButton`**: Google sign-in container with official iconography and crisp layout.

### 3.2 Form Inputs
- **`PremiumInput`**: 54dp height, dark surface background, 1px border shifting to 1.5px `#2F6BFF` on focus, clear icon, obscure toggle, and inline error text support.
- **`PhoneInput`**: Integrated country flag dropdown (supporting 🇱🇰 +94, 🇺🇸 +1, 🇬🇧 +44, etc.) + formatted number input.
- **`OtpCellInput`**: 6 distinct rounded cells with active border highlight, auto-focus traversal, and paste listener.

### 3.3 Messaging Components
- **`MessageBubble`**: Distinct corner radii:
  - Sent: `BorderRadius.only(topLeft: 16, topRight: 16, bottomLeft: 16, bottomRight: 4)` in electric cobalt.
  - Received: `BorderRadius.only(topLeft: 16, topRight: 16, bottomLeft: 4, bottomRight: 16)` in deep slate.
  - Status Indicators: Clock (`sending`), Single Check (`sent`), Double Grey Check (`delivered`), Double Blue Check (`read`), Red Warning + Retry CTA (`failed`).

### 3.4 Production States
- **`SkeletonList`**: Smooth shimmer animation matching exact row dimensions during cold loads.
- **`EmptyStateWidget`**: Clean vector icon, clear message, and purposeful CTA button.
- **`ErrorStateWidget`**: Actionable error description with primary retry button.
- **`OfflineBanner`**: Subtle top banner with amber accent indicating network reconnection status.

---

## 4. Accessibility & Responsive Matrix
- **Touch Target Assurance**: All interactive elements (buttons, icons, switches) maintain a minimum hit area of **48 x 48 dp**.
- **WCAG 2.1 AA Contrast**: All text on background meets or exceeds a **4.5:1** contrast ratio; large text meets **3.0:1**.
- **Responsive Viewport Support**:
  - Compact Phone: 375x812 / 390x844 (Mobile-first layout).
  - Tablet / Web: 768x1024 / 1024x768 / 1440x900 (Centered max-width constraint for auth & fluid chat split).
