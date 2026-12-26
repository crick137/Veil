<div align="center">

<img src="docs/assets/veil-logo.png" alt="Veil" width="88">

# Veil

**Born for Privacy.** A multi-platform privacy proxy, zero-console OS environment shield, and isolated digital identity workstation. Simple to use, zero telemetry, open source, and ad-free.

**English** · [简体中文](README.zh-CN.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Русский](docs/README.ru.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md)

[![Release](https://img.shields.io/github/v/release/crick137/Veil?style=flat-square&label=release)](https://github.com/crick137/Veil/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/crick137/Veil/total?style=flat-square&logo=github)](https://github.com/crick137/Veil/releases)
[![License](https://img.shields.io/github/license/crick137/Veil?style=flat-square)](LICENSE)
[![Privacy](https://img.shields.io/badge/privacy-zero%20telemetry-18181B?style=flat-square)](#why-veil-exists)

[Why Veil Exists](#why-veil-exists) · [Features](#features) · [How Veil Differs](#how-veil-differs) · [Download](#download) · [Screenshots](#screenshots) · [Build from source](#build-from-source) · [Disclaimer](#disclaimer)

</div>

<p align="center">
  <img alt="Veil privacy workstation on desktop and mobile" src="docs/assets/hero-preview.png" width="94%">
</p>

<p align="center">
  <img alt="Veil interactive walkthrough: switch proxy exit, auto-generate Tokyo identity, align Windows OS via Win32 FFI, and launch isolated C++ browser" src="docs/assets/demo.gif" width="94%">
</p>

## Why Veil Exists

**Privacy online shouldn't leak the second your IP changes.**

Modern ad networks, data brokers, and cross-site trackers no longer rely on IP addresses alone. Even behind a VPN or proxy, your operating system timezone, regional GeoID, locale headers, DNS cache, WebRTC local interfaces, browser Canvas/WebGL fingerprint, and reused personal emails quietly stitch your real identity back together.

**Veil was born to protect your privacy across every layer in one calm, local-first workstation** — with **zero analytics, zero telemetry, zero cloud lock-in, and zero ads**. Every profile, persona, and isolated browser environment stays strictly on your own device.

## Features

- **Privacy-first across Windows x64 and Android arm64 (non-root)** — monochrome, distraction-free interface with complete **7-language localization** (`en`, `zh`, `ja`, `ko`, `ru`, `fr`, `es`).
- **Hardened network & isolated service** — rule routing, latency probing, system proxy, TUN virtual NIC, bundled Mozilla + Windows trust roots, automatic multi-route subscription import fallback, bounded core self-healing, and a dedicated Rust **`VeilHelperService`** isolated from other clients.
- **Zero-console Win32 FFI OS privacy shield** — silently aligns Windows timezone, GeoID, system locale, preferred language order, and `TZ`/`LANG` using pure in-process `advapi32` / `kernel32` / `user32` (`SendNotifyMessageW`) / `dnsapi` calls. Zero `cmd.exe` or `powershell.exe` console flicker, with 1-click baseline snapshot restore. On non-root Android, native system intents jump directly to Date/Timezone and Language settings in one tap.
- **Compartmentalized Identity Studio (28 countries + OpenStreetMap)** — shields your real personal details during sign-ups and cross-region localization checks with exit-matched placeholder personas, real street coordinates, and per-identity account isolation.
- **Built-in disposable email & OTP radar** — protects your primary inbox from spam and cross-site correlation with multi-provider temporary addresses (`TempMail.io`, `Maildrop.cc`, `GuerrillaMail`), live OTP extraction, and full inbox deletion / cleanup.
- **Engine-level isolated browser (`VeilBrowser.exe`)** — standalone C++ Camoucat/Camoufox privacy container with WebRTC exit IP lock, IPv6 leak blocking, remote DNS, geolocation/timezone/locale alignment, local proxy auth passthrough, and strict per-profile cookie & storage compartmentalization.
- **100% open source, local-first, and ad-free**, released under GPL-3.0.

## How Veil Differs

Ordinary proxy clients hide only your IP address—leaving OS metadata, browser fingerprints, and personal email trails wide open to tracking. Veil defends all four privacy surfaces together:

| Privacy Surface | Ordinary Proxy Clients | Veil |
| :--- | :--- | :--- |
| **Network & DNS** | IP tunnel only; shared helper services collide or drop silently | Isolated **`VeilHelperService`** + auto-healing core + resilient multi-route subscription import + remote DNS & IPv6 leak guard |
| **OS Metadata** | Unprotected — host timezone, GeoID & locale contradict exit IP | **Pure Win32 FFI engine** (zero console popups): silently aligns OS timezone, GeoID, locale & env vars with 1-click restore; native Settings deep-links on Android |
| **Browser Fingerprint** | Regular browser or detectable JS privacy extensions | **Bundled `VeilBrowser.exe`** (C++ engine-level): WebRTC IP lock, Canvas/WebGL/Audio/Font shielding, proxy auth & isolated persistent containers |
| **Personal Data Exposure** | Forces reuse of real name, address, and email across sites | **Identity Studio**: 28-country privacy personas + OpenStreetMap coordinates + per-identity account vault |
| **Inbox Correlation** | Relies on external web tabs or leaks personal email | **Built-in multi-source disposable email** with live OTP extraction, one-tap deletion & full history cleanup |
| **Telemetry & Craft** | Bloated skins or undocumented network calls | **Monochrome Minimalist UI**, zero telemetry, zero ads, native **7 languages** |

## Download

Get the latest prebuilt binaries directly from [GitHub Releases](https://github.com/crick137/Veil/releases/latest):

| Platform | Package | Notes |
| :--- | :--- | :--- |
| **Windows 10 / 11 (x64)** | [`Veil-v1.0.0-windows-x64-installer.exe`](https://github.com/crick137/Veil/releases/latest/download/Veil-v1.0.0-windows-x64-installer.exe) | Self-extracting `.exe` package containing `Veil.exe`, `VeilHelperService.exe`, `VeilBrowser.exe`, and `FlClashCore.exe`. |
| **Windows 10 / 11 (x64)** | [`Veil-v1.0.0-windows-x64.zip`](https://github.com/crick137/Veil/releases/latest/download/Veil-v1.0.0-windows-x64.zip) | Portable archive — extract anywhere and run `Veil.exe`. |
| **Android (arm64-v8a)** | [`Veil-v1.0.0-android-arm64.apk`](https://github.com/crick137/Veil/releases/latest/download/Veil-v1.0.0-android-arm64.apk) | Non-root signed release APK (APK Signature Scheme v2 verified). |
| **Checksums** | [`SHA256SUMS.txt`](https://github.com/crick137/Veil/releases/latest/download/SHA256SUMS.txt) | SHA-256 verification hashes for every release asset. |

> **Windows TUN note:** Approve the one-time `VeilHelperService` installation prompt when enabling Virtual NIC (TUN). Avoid running two TUN-enabled proxy apps simultaneously so their virtual adapters do not contend for the Windows routing table.

## Screenshots

<table>
  <tr>
    <td><img src="docs/screenshots/identity-studio.png" alt="Identity Studio and Win32 OS Privacy Shield" /></td>
    <td><img src="docs/screenshots/proxies.png" alt="Monochrome Proxy Matrix" /></td>
  </tr>
  <tr>
    <td align="center"><strong>Identity Studio · Win32 FFI OS Privacy Shield &amp; Built-in Disposable Email</strong></td>
    <td align="center"><strong>Proxies · Dense Monochrome Node Matrix</strong></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/dashboard.png" alt="Veil Dashboard" /></td>
    <td><img src="docs/screenshots/identity-zh.png" alt="Multilingual UI Preview" /></td>
  </tr>
  <tr>
    <td align="center"><strong>Dashboard · Real-Time Throughput &amp; Service Health</strong></td>
    <td align="center"><strong>Native 7-Language Localization (Simplified Chinese Preview)</strong></td>
  </tr>
</table>

## Transparent Privacy & Platform Boundaries

- **Windows Host Hardware:** OS alignment protects software-level timezone, GeoID, culture, language priority, and env vars. Veil intentionally does **not** alter motherboard serials, NIC MAC addresses, or Windows `MachineGuid`. Use `VeilBrowser.exe` for web fingerprint compartmentalization, or a dedicated VM for native binaries that read hardware IDs.
- **Android Non-Root Sandbox:** Without root, Android prohibits silent changes to system-wide clock or hardware IDs. Veil provides full VPN routing, Identity Studio compartmentalization, built-in disposable email, and native 1-tap shortcuts straight to Android Date/Timezone and Language settings.
- **Placeholder Phone Formats:** Country-formatted phone numbers follow national numbering rules for privacy-preserving form testing; they do not receive real carrier SMS messages (email OTPs are natively supported).

## Build from source

Prerequisites: [Flutter](https://docs.flutter.dev/get-started/install) (stable channel; see the SDK constraint in `pubspec.yaml`), [Rust](https://rustup.rs/) (stable), Visual Studio 2022 C++ Desktop workload (Windows), Python 3.11+ with PyInstaller (`sidecar/veil_browser`), and Android SDK/NDK (Android).

```bash
git clone https://github.com/crick137/Veil.git
cd Veil
flutter pub get

# 1. Verify Dart, CA roots & native Win32 FFI tests
flutter test test/identity_hub_test.dart test/core/desktop/helper_service_key_test.dart

# 2. Build isolated Rust VeilHelperService (Windows)
cd services/helper
cargo test --features windows-service
cargo build --release --features windows-service

# 3. Build standalone VeilBrowser.exe sidecar (Windows)
cd ../../sidecar/veil_browser
pip install -r requirements.txt
pyinstaller --noconfirm --clean VeilBrowser.spec

# 4. Build Windows x64 & Android arm64 releases
cd ../..
flutter build windows --release --dart-define=APP_ENV=stable
flutter build apk --release --target-platform android-arm64 --dart-define=APP_ENV=stable
```

## Disclaimer

> **Please read carefully before downloading, compiling, or running Veil.**

1. **Privacy & Lawful Purpose Only:** Veil was created exclusively for personal digital privacy protection, anti-tracking research, cross-region software localization QA (i18n/L10n), and authorized security evaluation.
2. **Prohibited Activities:** Do **not** use this software for fraud, identity theft, account abuse, spam, unauthorized intrusion, bypassing lawful controls, or any activity that violates applicable local, national, or international laws and third-party terms of service.
3. **User Responsibility:** All generated persona records are synthetic privacy placeholders and disposable mailboxes interface with public temporary inbox providers. Users bear sole legal and ethical responsibility for their configuration, usage, and any third-party proxy servers they connect to.
4. **No Warranty:** This software is provided **"AS IS"**, without warranty of any kind, express or implied. In no event shall the authors or contributors be liable for any direct, indirect, incidental, or consequential damages arising from its use.

## Acknowledgements

Veil is built on [FlClash](https://github.com/concord-net/FlClash) (GPL-3.0), a multi-platform proxy client based on ClashMeta. The OS privacy shield, Identity Studio, disposable-email module, Rust `VeilHelperService`, and C++ `VeilBrowser` isolation layer are Veil's own additions on top of that foundation. Thanks to the FlClash and ClashMeta contributors for the open-source base.

## Support & License

Starring the repository helps more privacy-conscious users discover Veil. Bug reports and ideas are welcome on [GitHub Issues](https://github.com/crick137/Veil/issues).

Veil is released under the [GPL-3.0 license](LICENSE).
