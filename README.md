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

## Testing on Simulators

Hardware sensors aren't required camera and biometric checks fall back gracefully on iOS Simulator and Android Emulator.

In **Profile & Settings**, you can toggle:
- **Simulate dashboard load failure**  triggers the error state and **Try again** flow.
- **Simulate liveness check failure**  routes into the **Liveness failed** screen.
- **Simulate card not eligible for wallet**  shows the ineligible-card banner in Flow A.
- **Wallet button platform preview**  switch between **Native OS**, **Apple Wallet**, and **Google Wallet**.
- **Identity status preview**  switch between `Not started`, `In review`, and `Verified`.
- **Component Gallery**  inspect every `wm_ui` component in Light and Dark mode.

## Structure

- **`packages/wm_ui`**  Pure UI tokens (`WmColors`, `WmTypography`, `WmSpacing`, `WmRadius`, `WmMotion`, `WmTheme`) and 11 reusable components with no business logic.
- **`lib/data` & `lib/domain`**  `DashboardRepository` contract and `MockDashboardRepository`, which loads `assets/data/dashboard.json` and seeds 1,000 `ActivityItem` records.
- **`lib/core/liveness_sequence.dart`**  `LivenessSequenceController`, a pure-Dart state machine handling randomized pose order, hold progress, timeouts, and failure states.
- **State management**  `flutter_riverpod` (`AsyncNotifier` / `Notifier`) for clean UI separation and test overrides.

## Security & Performance

- **Card details** stay masked (`•••• •••• •••• 4417`) until unlocked via `local_auth` (with a simulator passcode fallback), auto-hide after 30 seconds, and hide immediately when backgrounded. PANs and CVVs are never logged.
- **KYC captures** (document photos and liveness selfies) are encrypted in memory with **AES-GCM-256** (`cryptography`) using a key stored in `flutter_secure_storage`, written to app-private temp storage (`wm_kyc_encrypted/`), and purged on submission, retake, or cancellation.
- **Scrolling & startup**  `Poppins` and `dashboard.json` (~1 KB) are bundled locally, and `ActivityScreen` renders the 1,000-item list with `ListView.builder` and `ValueKey(item.id)` for smooth 60 fps scrolling.

## Key Dependencies

| Package | Purpose |
| --- | --- |
| `flutter_riverpod` | State management and test overrides |
| `camera` | Live front/rear camera preview |
| `file_picker` | JPG/PNG/PDF document selection |
| `permission_handler` | Camera permission & Settings deep-link |
| `local_auth` | Biometric / passcode gate for card details |
| `flutter_secure_storage` | Keychain / Keystore storage for keys & prefs |
| `cryptography` | AES-GCM-256 encryption for KYC captures |
| `path_provider` | App-private temp directory resolution |
| `flutter_svg` | Rendering custom SVG icons |

## Next Steps

- Hook up on-device ML Kit face-landmark detection for live pose estimation.
- Add end-to-end `integration_test` coverage on physical devices.
- Localize copy into Shona and Ndebele.

## Screenshots

| Dashboard | Recent Activity | Card Details | Add to Wallet | Component Gallery |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard_home.jpg" width="160" alt="Dashboard" /> | <img src="docs/screenshots/dashboard_activity.png" width="160" alt="Recent Activity" /> | <img src="docs/screenshots/cards_details.jpg" width="160" alt="Card Details" /> | <img src="docs/screenshots/wallet_confirm.png" width="160" alt="Add to Wallet" /> | <img src="docs/screenshots/component_gallery.png" width="160" alt="Component Gallery" /> |
