<div align="center">
  <img src="assets/veil-logo.png" alt="Veil Logo" width="112" height="112" />
  <h1>Veil</h1>
  <p><strong>프라이버시를 위해 탄생한 풀스택 프록시, OS 환경 보호 및 격리 디지털 아이덴티티 워크스테이션 (텔레메트리 없음 · 광고 없음)</strong></p>
  <p>
    <a href="../README.md">English</a> &middot;
    <a href="../README.zh-CN.md">简体中文</a> &middot;
    <a href="README.ja.md">日本語</a> &middot;
    <a href="README.ko.md"><strong>한국어</strong></a> &middot;
    <a href="README.ru.md">Русский</a> &middot;
    <a href="README.fr.md">Français</a> &middot;
    <a href="README.es.md">Español</a>
  </p>
  <p>
    <a href="https://github.com/crick137/Veil/releases"><img src="https://img.shields.io/github/v/release/crick137/Veil?style=flat-square&label=release" alt="Release" /></a>
    <img src="https://img.shields.io/github/downloads/crick137/Veil/total?style=flat-square&logo=github" alt="Downloads" />
    <img src="https://img.shields.io/github/license/crick137/Veil?style=flat-square" alt="License" />
  </p>
</div>

<p align="center">
  <img alt="Veil workstation on desktop and mobile" src="assets/hero-preview.png" width="94%" />
</p>

<p align="center">
  <img alt="Veil 데모: 프록시 출구 전환, 자동 지역 아이덴티티 생성, Win32 FFI OS 동기화 및 격리 C++ 브라우저 실행" src="assets/demo.gif" width="94%" />
</p>

---

## 개요

대부분의 프록시 클라이언트는 출구 IP만 변경합니다. 도쿄, 런던 또는 샌프란시스코 노드로 전환하더라도 운영체제의 시간대, GeoID, 로캘, DNS 캐시, 브라우저의 WebRTC 주소와 Canvas/WebGL 지문은 여전히 실제 호스트 환경을 노출합니다.

**Veil**은 절제된 모노크롬 미니멀리즘 인터페이스 아래 4개의 계층을 하나로 통합한 크로스플랫폼 워크스테이션입니다.

1. **네트워크 계층**: Mihomo 코어 + 가상 NIC(TUN), 완전 독립 Windows 서비스 `VeilHelperService`, 예기치 않은 코어 종료 시 자동 자가 복구, Mozilla + Windows 통합 루트 인증서 번들.
2. **OS 환경 계층**: 자체 설계한 **순수 Win32 FFI 제로 콘솔 동기화 엔진** (`cmd.exe`/`powershell.exe` 실행 없음). 시간대, 국가 GeoID, 지역 형식, 기본 언어 순서 및 `TZ`/`LANG` 환경 변수를 조용히 동기화하고 원클릭으로 초기 스냅샷으로 복원합니다.
3. **브라우저 격리 계층**: Camoucat/Camoufox 기반 C++ 엔진 레벨 안티디텍트 브라우저 `VeilBrowser.exe`. WebRTC 출구 IP 고정, IPv6 유출 차단, 원격 DNS, 지리 위치/시간대/언어 실시간 동기화, 로컬 프록시 인증 전달 및 프로필별 완전 격리를 지원합니다.
4. **디지털 아이덴티티 계층**: 28개국 규칙 엔진 + 실시간 OpenStreetMap 실제 도로명 좌표 기반의 **Identity Studio**와 자동 OTP 코드·인증 링크 추출을 지원하는 멀티 소스 임시 이메일을 기본 내장합니다.

---

## 일반 프록시 클라이언트와의 핵심 차이

| 구분 | 일반 프록시 클라이언트 | Veil |
| :--- | :--- | :--- |
| **네트워크 및 서비스 격리** | IP 라우팅만 제공, 유사 클라이언트 간 서비스 충돌 빈번 | Mihomo 코어 + **독립 `VeilHelperService`**(고유 서비스명·레지스트리·방화벽 규칙) + 자동 자가 복구 |
| **시스템 환경 동기화** | 미지원 | **순수 Win32 FFI 엔진**으로 검은 창 없이 시간대·GeoID·로캘·언어 일괄 동기화 및 원상 복구 |
| **안티디텍트 브라우저** | 일반 브라우저 또는 취약한 JS 확장 의존 | **C++ 엔진 레벨 `VeilBrowser.exe`** (WebRTC IP 고정, Canvas/WebGL/Audio/폰트/DNS 격리) |
| **아이덴티티 및 주소 데이터** | 외부 사이트 수동 조회 필요 | **Identity Studio**: 28개국 로컬 규칙 + OpenStreetMap 실시간 도로 좌표 + 계정 관리 |
| **임시 이메일 및 OTP** | 별도 웹페이지 수동 확인 | **내장 멀티 소스 임시 메일** + 실시간 폴링 및 OTP 코드/링크 자동 추출 |
| **플랫폼 및 다국어** | 제한적 언어 지원 | **Windows x64 + Android arm64(비루팅)**, **7개 언어 네이티브 지원** |

---

## 실제 스크린샷

![Veil Dashboard](screenshots/dashboard.png)
![Veil Identity Studio](screenshots/identity-studio.png)
![Veil Proxies](screenshots/proxies.png)

---

## 기술적 경계 안내

- **Windows 하드웨어 식별자**: OS 수준의 지역·시간대·언어·네트워크만 동기화하며, 메인보드 시리얼, MAC 주소 또는 Windows `MachineGuid`는 시스템 안정성을 위해 변경하지 않습니다.
- **Android 비루팅 샌드박스**: 루팅 없는 Android 환경에서는 시스템 전역 시간대나 하드웨어 식별자를 백그라운드에서 강제 변경할 수 없습니다. Android 버전은 VPN 트래픽 라우팅, 아이덴티티/계정 보관함, 내장 임시 이메일 및 시스템 설정 바로가기를 제공합니다.
- **생성 전화번호**: 각국 실제 번호 체계에 맞춘 테스트용 번호이며, 실제 통신사 SMS 수신 기능은 포함하지 않습니다(이메일 OTP 수신은 기본 내장).

---

## 면책 조항 (Disclaimer)

1. **사용 목적**: 본 소프트웨어는 네트워크 기술 연구, 개인정보 보호, 다지역 소프트웨어 로컬라이제이션 테스트(i18n/L10n QA) 및 합법적인 보안 연구 용도로만 제공됩니다.
2. **금지 행위**: 사기, 신원 도용, 무단 접근, 대량 계정 악용 등 관련 법령이나 제3자 서비스 약관을 위반하는 모든 행위에 본 소프트웨어를 사용할 수 없습니다.
3. **사용자 책임**: 본 소프트웨어의 사용, 수정, 배포 및 프록시 노드 연결로 인해 발생하는 모든 법적 책임은 전적으로 사용자 본인에게 있습니다.
4. **무보증**: 본 소프트웨어는 "있는 그대로(AS IS)" 제공되며 어떠한 명시적·묵시적 보증도 하지 않습니다. 개발자 및 기여자는 본 소프트웨어의 사용으로 발생하는 직·간접적 손해에 대해 책임을 지지 않습니다.

---

## 라이선스

**GNU General Public License v3.0 (GPL-3.0)** 라이선스로 배포됩니다. 자세한 내용은 [LICENSE](../LICENSE)를 참조하세요.
