> Status: Current | Last updated: 2026-12-14

# Mobile decisions

[Security decisions](SECURITY_DECISIONS.md) is the mobile architecture and security decision register. Its implemented decisions cover feature-first layering, Dart define configuration, English/Urdu localization, typed API errors, secure session storage and GoRouter auth redirects. The register records the pending explicit Android storage option.

## C1 server contracts

- The mobile router uses the active profile status and missing fields returned by the backend. Continuing later defers the initial reminder for that session. A profile-dependent action denied by the server opens the completion screen again.
- The mobile app shows test checkout only when the public feature catalogue enables payments. The backend determines the fee, hold expiry and payment result.
- The mobile client uses published vital constraints for input validation. Clinical warning bands and reference seeds require approval before activation.

## 2026-12-14: U1 contrast, branding and system theme alignment

- Default `themeModeProvider` to `ThemeMode.system` persisted under `hd_theme_mode`, and derive dark asset selection (`AppAssets.logoWidget` / `emblemWidget`) from `Theme.of(context).brightness == Brightness.dark` so system dark mode swaps assets properly.
- Apply `U-20` placement rules: compact `emblem` in drawers (`ExcludeSemantics` next to wordmark text) and full `logo` / `logo-white` on Splash, Auth forms, and Home app bar.
- Exclude cross-OS font-antialiasing pixel comparisons from `u1_contrast_and_screens_test.dart` (relying instead on programmatic WCAG 2.2 AA ratio and widget layout assertions across 52 rendered screen configurations), while keeping Linux CI goldens strict in `design_system_golden_test.dart`.

## 2026-12-13: Human-only commit authorship

Commits are authored by the human developers listed in `.githooks/allowed-identities.txt`. Coding tools do not commit, push or add co-author trailers on their own. Local hooks and the Commit Policy workflow enforce this for new commits only; existing history is left as it is. Details: [Git authorship governance](GIT_GOVERNANCE.md).
