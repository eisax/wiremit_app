# Wiremit Mobile (Flutter)

A Flutter prototype for Wiremit covering the **Dashboard**, **Add Card to Apple Pay / Google Pay** (Flow A), and **Identity Verification with Liveness Check** (Flow B), built on top of a standalone design-system package ([`packages/wm_ui`](packages/wm_ui)).

## Getting Started

```bash
(cd packages/wm_ui && flutter pub get)
flutter pub get
flutter run
```

### Tests & Analysis

```bash
# Design-system package
(cd packages/wm_ui && flutter analyze --no-fatal-infos && flutter test)

# App unit, widget, and golden tests
flutter analyze --no-fatal-infos
flutter test
```

## Simulators & Debug Switches

Hardware sensors aren't required — camera, file picking, and biometric checks fall back gracefully on **iOS Simulator** and **Android Emulator**.

In **Profile & Settings**, you can toggle:
- **Simulate dashboard load failure** — triggers the error state and **Try again** flow.
- **Simulate liveness check failure** — routes into the **Liveness failed** screen with recovery advice.
- **Simulate card not eligible for wallet** — shows the ineligible-card banner in Flow A.
- **Wallet button platform preview** — switch between **Native OS**, **Apple Wallet**, and **Google Wallet**.
- **Identity status preview** — switch between `Not started`, `In review`, and `Verified`.
- **Component Gallery** — inspect every `wm_ui` component in Light and Dark mode.

## Architecture & Patterns

- **Design System (`packages/wm_ui`)**: Pure UI tokens (`WmColors` via `ThemeExtension`, `WmTypography`, `WmSpacing`, `WmRadius`, `WmMotion`, `WmTheme`) and 11 reusable components with zero business logic.
- **Repository & DTO Mapping (`lib/data`, `lib/domain`)**: `DashboardRepository` defines the contract implemented by `MockDashboardRepository`, mapping `assets/data/dashboard.json` DTOs into immutable domain models and seeding 1,000 `ActivityItem` records.
- **Pure-Dart State Machine (`lib/core/liveness_sequence.dart`)**: `LivenessSequenceController` encapsulates randomized pose order, hold progress, timeouts, and failure transitions independently of Flutter widgets for deterministic unit testing.
- **State Management (`flutter_riverpod`)**: `AsyncNotifier` and `Notifier` providers decouple screens from repositories and preferences, enabling clean test overrides without `BuildContext` coupling.

## Platform Wallet Guidelines

- **Apple Pay (iOS)**: Follows Apple's *Apple Pay Identity & Human Interface Guidelines* — uses `"Add to Apple Wallet"` wording and the high-contrast black pill badge with Apple Pay mark.
- **Google Pay (Android)**: Follows *Google Wallet Brand Guidelines* — uses `"Add to Google Wallet"` wording and Google Wallet's rounded pill button treatment adapted to light/dark surfaces.

## Security & Privacy

- **Card details** stay masked (`•••• •••• •••• 4417`) until unlocked via `local_auth` (with a simulator passcode fallback), auto-hide after 30 seconds, and hide immediately when backgrounded (`WidgetsBindingObserver` / `AppLifecycleState`). PANs and CVVs are never logged.
- **KYC captures** (document photos and liveness selfies) are encrypted in memory with **AES-GCM-256** (`cryptography`) using a 256-bit key stored in `flutter_secure_storage`, written to app-private temp storage (`wm_kyc_encrypted/`), and purged on submission, retake, or cancellation.

## Performance & DevTools

- **Startup**: `Poppins` font weights and `assets/data/dashboard.json` (~1 KB) are bundled locally (zero network or runtime font-fetch overhead).
- **60 fps Scrolling & DevTools Observation**: Using Flutter DevTools' Widget Rebuild Profiler while toggling balance visibility on the Dashboard, we ensured `ActivityScreen` renders its 1,000 seeded items lazily via `ListView.builder` with `ValueKey(item.id)` and isolated Riverpod `select`/watchers so hiding the balance only rebuilds `WmAmountDisplay` rather than the activity list.

## Package Dependencies

| Package | What it does | Why we chose it | Cost to remove it |
| --- | --- | --- | --- |
| `flutter_riverpod` | State management & DI | Compile-safe providers, easy test overrides, no `BuildContext` needed | Medium — refactor notifiers to `InheritedWidget`/`ChangeNotifier` |
| `camera` | Live front/rear camera preview | Official Flutter plugin for document & liveness camera frames | High — requires platform channel code for CameraX/AVFoundation |
| `file_picker` | JPG/PNG/PDF document selection | Clean cross-platform system picker with extension filtering | Medium — replace with custom `MethodChannel` document picker |
| `permission_handler` | Camera permission & Settings link | Handles `denied` vs `permanentlyDenied` and `openAppSettings()` | Low — small platform channel for permission & settings intent |
| `local_auth` | Biometric / passcode gate | Official plugin for Face ID, Touch ID, and Android BiometricPrompt | Medium — requires native biometric channel wrappers |
| `flutter_secure_storage` | Keychain / Keystore storage | Stores AES-GCM key and persisted user preferences securely | Medium — requires Keychain/EncryptedSharedPreferences channel |
| `cryptography` | AES-GCM-256 encryption | Pure-Dart + FFI authenticated encryption for KYC captures | Medium — swap for `pointycastle` or native crypto channel |
| `path_provider` | App-private temp directory | Resolves OS temp directory for `wm_kyc_encrypted/` | Low — single `MethodChannel` call per platform |
| `flutter_svg` | Custom SVG icon rendering | Renders crisp 24 px, 1.5 px stroke brand/nav icons | Low — convert SVGs to PNG/icon font |
| `cupertino_icons` | iOS-style icon glyphs | Standard Flutter iOS icon support | Low — use Material/custom SVG icons only |

## UX Rationale

- **UX Principles Applied**:
  - *Fitts's Law*: Primary actions use full-width 52 px pill buttons (`WmButton`), and all interactive controls enforce at least 48×48 touch targets (`WmSpacing.minTouchTarget`).
  - *Hick's Law & Progressive Disclosure*: Each step in Flows A and B focuses on one decision (card summary & terms → 6-digit OTP; document type & capture → liveness → review), keeping cognitive load low.
  - *Nielsen's Heuristics (Visibility of System Status)*: Skeleton loaders (`WmSkeleton`), `WmStepIndicator`, countdown timers, and clear `WmStatusChip` badges keep the user informed at every stage.
- **Designing for Trust**: Financial and identity flows ask for sensitive data. Card numbers remain masked by default, auto-hide after 30 seconds, and clear on app-switcher transitions. Before requesting camera access, Flow B explains *why* the camera is needed and reassures the user that photos are encrypted on-device and deleted after submission.
- **Palette & WCAG AA Contrast**: Built around Wiremit's brand palette — Deep Teal (`#022731`) and Vibrant Green (`#17CF17` light) / Neon Lime (`#63E45B` dark) on neutral surfaces (`#F4F4F4`/`#FFFFFF` light, `#000506`/`#001920` dark). Every text/background pair meets WCAG AA (≥ 4.5:1): e.g., light `textPrimary` on `background` is 14.28:1, light `textSecondary` (`#646D70`) on `background` is 4.82:1, and light `error` was darkened to `#D31E2B` (4.78:1 on `#F4F4F4`, 5.26:1 on `#FFFFFF`).
- **Apps We Aspire To**:
  - *Wise*: Clear tabular figures (`FontFeature.tabularFigures`), transparent fee/status chips, and calm multi-step verification.
  - *Monzo*: Instant card security controls and human, non-blaming error recovery.
  - *Apple Wallet*: High-trust biometric reveal and clean card presentation.
- **Deliberate Deviation from Wireframes**: Added a 4-tab bottom navigation shell (`Home`, `Cards`, `Activity`, `Profile`) so the Dashboard stays uncluttered while giving 1-tap access to the 1,000-item activity list, debug switches, and Component Gallery.
- **Form vs. Function Trade-off**: In `LivenessCheckScreen`, we paired a calm, deterministic pose-hold timer with `SemanticsService.sendAnnouncement`, `HapticFeedback`, and `WmMotion.durationOf` (reduce-motion) instead of heavy animations or fragile heuristics, prioritizing accessibility and 60 fps stability across low-end devices and simulators.

## Assumptions & Next Steps

- **Assumptions**: Simulated 6-digit OTP accepts any 6 digits except `000000` (locked after 3 wrong attempts); simulator builds fall back to a mock capture payload when no physical camera is present.
- **Next Steps**:
  - Hook up on-device ML Kit face-landmark detection for live pose estimation.
  - Add end-to-end `integration_test` coverage on physical Android and iOS devices.
  - Localize copy into Shona and Ndebele.

## Project Logs

- [DECISIONS.md](DECISIONS.md) — dated architecture, design, and trade-off log.
- [AI_USAGE.md](AI_USAGE.md) — transparent disclosure of AI tools used and verification performed.

## Screenshots

| Dashboard | Recent Activity | Card Details | Add to Wallet | Component Gallery |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard_home.jpg" width="160" alt="Dashboard" /> | <img src="docs/screenshots/dashboard_activity.png" width="160" alt="Recent Activity" /> | <img src="docs/screenshots/cards_details.jpg" width="160" alt="Card Details" /> | <img src="docs/screenshots/wallet_confirm.png" width="160" alt="Add to Wallet" /> | <img src="docs/screenshots/component_gallery.png" width="160" alt="Component Gallery" /> |
