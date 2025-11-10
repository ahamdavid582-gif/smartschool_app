## SmartSchool App — Copilot / AI agent instructions

This file gives concise, actionable pointers to help an AI coding agent be immediately productive in this Flutter project.

Quick facts
- Project type: Flutter mobile (multi-platform) app. Entry: `lib/main.dart`.
- UI pages live in `lib/pages/` (each page is a separate StatefulWidget/StatelessWidget file).
- Minimal external dependencies (see `pubspec.yaml`); lints enabled via `flutter_lints`.

Architecture & patterns (what to expect)
- Simple local state management: pages use `setState` and callbacks (e.g., `LoginPage(onLoginSuccess: ...)`).
- Navigation: uses `Navigator.push` / `pushReplacement` with `MaterialPageRoute` (see `lib/pages/dashboard_page.dart`).
- Drawer-driven menu when logged in: `DashboardPage` controls `isLoggedIn` and shows a `Drawer` with `ListTile` items mapped to page widgets.
- Authentication is currently a dummy client-side flow: `LoginPage` accepts any email and the password `test` (see `lib/pages/login_page.dart`). Treat this as a test stub, not real auth.

Where to make common changes
- Add new screens: create `lib/pages/<name>_page.dart`, export a widget class `XxxPage`, then import + add to the Dashboard drawer (see `buildDrawerItem` in `dashboard_page.dart`).
- Services & models: there is no `lib/services` or `lib/models` directory yet — add them for backend integration (place API clients under `lib/services/` and DTOs under `lib/models/`).
- Assets: no app assets are declared in `pubspec.yaml`; if adding images/fonts, update `flutter.assets` and `flutter.fonts` sections in `pubspec.yaml`.

Integration points & external deps
- Native platforms are present (`android/`, `ios/`, `windows/`, `linux/`, `macos/`). Platform-specific code belongs under those folders.
- No network/backend client is present. If integrating an API, add an HTTP client (e.g., `dio` or `http`) under `lib/services/` and call from pages or via a simple provider.

Developer workflows & commands (PowerShell / Windows)
- Fetch deps: `flutter pub get`
- Run app (device/emulator): `flutter run` (or target device: `flutter run -d windows` / `-d emulator-5554`)
- Hot reload while running: press `r` in the `flutter run` terminal session or use your IDE's hot-reload button.
- Analyze: `flutter analyze`
- Tests: `flutter test` (there is a sample `test/widget_test.dart`).
- Build release APK: `flutter build apk` (or `flutter build ios` on macOS)

Project-specific conventions
- File naming: pages use snake_case filenames with a trailing `_page.dart` (e.g., `dashboard_page.dart`).
- Widget naming: use PascalCase and end page classes with `Page` (e.g., `DashboardPage`).
- Navigation: prefer `MaterialPageRoute` consistent with current code; when replacing Dashboard, use `pushReplacement` for root changes.
- UI state: avoid introducing global state libraries unless necessary; follow the existing lightweight `setState` + callbacks pattern for small features.

Examples from this repo
- Opening the login dialog: `DashboardPage._showLoginDialog` builds an `AlertDialog` whose content is `LoginPage(onLoginSuccess: _handleSuccessfulLogin)`.
- Drawer item navigation: `buildDrawerItem(context, Icons.payment, 'Payments', const PaymentsPage())` — add similar entries to wire new pages.

Action guidance for AI agents (do this first)
1. When implementing UI changes, update `lib/pages/*`, run `flutter analyze`, then `flutter run` and hot-reload to verify visuals.
2. For adding backend integration: create `lib/services/auth_service.dart` and swap `LoginPage.login()` to call the service; keep the `onLoginSuccess` callback shape to minimize callers' churn.
3. When modifying navigation, search for `Navigator.push` / `pushReplacement` to find existing patterns and mirror them.

Safety & assumptions
- Do not assume presence of a backend; treat `LoginPage` behavior as a test stub and document any added real auth flows.
- Avoid committing secrets or API keys; store config in platform-specific secure stores or CI secrets if needed.

If anything above is unclear or you want examples for a specific change (add page, wire API, convert auth), tell me which task and I'll update this file with concrete code snippets and tests.

-- end
