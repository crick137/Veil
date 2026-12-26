# Changelog

All notable changes to Veil are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- CI workflow (Flutter tests + Rust helper service tests on Windows)
- Contributing guide, security policy, code of conduct, PR template

## [1.0.0] - 2026-12-25

### Added

- First public release: Windows x64 installer + portable zip, Android arm64 APK, SHA256SUMS
- Zero-console Win32 FFI OS privacy shield (timezone, GeoID, locale, language order, `TZ`/`LANG`) with 1-click baseline restore
- Rust `VeilHelperService` isolated Windows service with TUN support
- C++ `VeilBrowser.exe` isolated browser (WebRTC exit IP lock, IPv6 leak blocking, remote DNS, per-profile storage isolation)
- Identity Studio: 28-country placeholder personas with OpenStreetMap coordinates
- Built-in disposable email with OTP extraction
- 7-language localization (en, zh, ja, ko, ru, fr, es), zero telemetry, zero ads
