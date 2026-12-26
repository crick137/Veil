# Contributing to Veil

Thanks for your interest in Veil — an open-source (GPL-3.0) privacy proxy
for Windows and Android, built on [FlClash](https://github.com/concord-net/FlClash).

## Reporting bugs

Please use the bug report issue template and include:

- Veil version (see the release tag) and platform (Windows x64 / Android arm64)
- Steps to reproduce, expected vs. actual behavior
- Logs or screenshots with personal data removed

**Never paste real subscription links, email addresses, identity profiles,
or credentials into an issue.** Use placeholder data.

## Development setup

Prerequisites: Flutter (see `pubspec.yaml` for the exact SDK constraint),
Rust stable, Visual Studio 2022 C++ Desktop workload (Windows),
Python 3.11+ with PyInstaller (`sidecar/veil_browser`), Android SDK/NDK (Android).

```bash
git clone https://github.com/crick137/Veil.git
cd Veil
flutter pub get
flutter test test/identity_hub_test.dart test/core/desktop/helper_service_key_test.dart
cd services/helper && cargo test --features windows-service
```

See "Build from source" in the README for full release builds.

## Pull requests

- Keep changes focused; describe what changed, why, and how you tested it.
- Run the tests above before submitting.
- Contributions must be compatible with GPL-3.0.
- If your change touches code inherited from FlClash, say so in the PR
  description so upstream fixes can be tracked.

## Project scope

Veil is built for personal digital privacy, anti-tracking research,
cross-region localization QA (i18n/L10n), and authorized security
evaluation. Feature requests aimed at fraud, account abuse, spam, or
bypassing lawful controls are out of scope and will be closed.

## Code of conduct

Participation is governed by our [Code of Conduct](CODE_OF_CONDUCT.md).
