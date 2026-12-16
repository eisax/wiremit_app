# Decisions Log

- **2026-12-14**: I extracted design tokens and reusable widgets into a local `packages/wm_ui` package to keep UI styling decoupled from app business logic.
- **2026-12-14**: I chose `flutter_riverpod` for state management and DI so I can override repositories cleanly in unit and widget tests without depending on `BuildContext`.
- **2026-12-14**: I started with an Emerald palette (`#0A7C4E` light / `#2EC486` dark) on cool slate surfaces (`#F8FAFC` / `#0B1115`) to match the wireframe actions while meeting WCAG AA contrast.
- **2026-12-14**: I bundled `Poppins` (`Regular`, `Medium`, `SemiBold`) in `assets/fonts/` so typography works offline without runtime font fetching.
- **2026-12-14**: I reused `flutter_secure_storage` to persist theme mode and balance visibility alongside the AES-GCM key instead of adding `shared_preferences`.
- **2026-12-14**: I separated `LivenessSequenceController` into a pure-Dart state machine so pass, timeout, and failure transitions are straightforward to unit test.
- **2026-12-14**: I added `flutter_svg` to render custom `24x24` 1.5 px outlined and solid icons from `assets/icons/` for the bottom navigation bar and notification button.
- **2026-12-14**: I updated `WmColors` and `WmCardTile` to Wiremit's official brand palette (`#022731` deep teal, `#000506` → `#00262E` dark gradient, `#17CF17` vibrant green, `#63E45B` neon lime, and semantic accents `#15D24A` / `#FFA400` / `#F7323F` / `#3A91E2`) while keeping all text/background pairings at or above WCAG AA.
- **2026-12-16**: I darkened light-mode `WmColors.error` from `#F7323F` to `#D31E2B` after checking WCAG AA contrast on `#F4F4F4` (4.78:1) and `#FFFFFF` (5.26:1), and removed the unused `material_ui` dependency from `pubspec.yaml`.
