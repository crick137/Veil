<div align="center">

<img src="docs/assets/veil-logo.png" alt="Veil" width="88">

# Veil

**为隐私而生。** 全栈跨平台隐私代理、零黑框系统环境防护与数字身份隔离工作站。开箱即用，零遥测、零广告、完全开源。

[English](README.md) · **简体中文** · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Русский](docs/README.ru.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md)

[![Release](https://img.shields.io/github/v/release/crick137/Veil?style=flat-square&label=release)](https://github.com/crick137/Veil/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/crick137/Veil/total?style=flat-square&logo=github)](https://github.com/crick137/Veil/releases)
[![License](https://img.shields.io/github/license/crick137/Veil?style=flat-square)](LICENSE)
[![Privacy](https://img.shields.io/badge/privacy-%E9%9B%B6%E9%81%A5%E6%B5%8B-18181B?style=flat-square)](#%E4%B8%BA%E4%BD%95%E8%80%8C%E7%94%9F)

[为何而生](#%E4%B8%BA%E4%BD%95%E8%80%8C%E7%94%9F) · [核心特性](#%E6%A0%B8%E5%BF%83%E7%89%B9%E6%80%A7) · [与普通客户端的区别](#%E4%B8%8E%E6%99%AE%E9%80%9A%E4%BB%A3%E7%90%86%E5%AE%A2%E6%88%B7%E7%AB%AF%E7%9A%84%E5%8C%BA%E5%88%AB) · [下载安装](#%E4%B8%8B%E8%BD%BD%E5%AE%89%E8%A3%85) · [真实截图](#%E7%9C%9F%E5%AE%9E%E6%88%AA%E5%9B%BE) · [从源码构建](#%E4%BB%8E%E6%BA%90%E7%A0%81%E6%9E%84%E5%BB%BA) · [免责声明](#%E5%85%8D%E8%B4%A3%E5%A3%B0%E6%98%8E)

</div>

<p align="center">
  <img alt="Veil 隐私工作站桌面端与移动端总览" src="docs/assets/hero-preview.png" width="94%">
</p>

<p align="center">
  <img alt="Veil 完整工作流演示：切换出口节点、自动匹配区域身份、Win32 FFI 零黑框对齐系统环境、启动隔离 C++ 浏览器" src="docs/assets/demo.gif" width="94%">
</p>

## 为何而生

**真正的数字隐私，不该在换完 IP 的下一秒就泄露。**

现代广告追踪网络、数据经纪商与跨站风控早已不只看 IP。即便挂上了普通代理或 VPN，宿主机暴露的操作系统时区、国家 GeoID、语言头、本地 DNS 缓存、WebRTC 真实网卡地址、Canvas/WebGL 浏览器指纹以及重复使用的个人真实邮箱，依然会把你的真实身份拼得一清二楚。

**Veil 为端到端个人数字隐私保护而诞生**——把网络路由、系统环境对齐、浏览器内核级隔离与匿名身份/临时邮箱封装进一个克制、纯本地运行的工作站中。**零数据上报、零云端绑定、零广告**，所有身份档案与隔离容器只保存在你的设备本地。

## 核心特性

- **Windows x64 与 Android arm64（免 Root）双端隐私工作站** — 克制的黑白灰 Monochrome 极简界面，全模块完整原生支持 **7 国语言**（中 / 英 / 日 / 韩 / 俄 / 法 / 西）。
- **独立服务与防泄漏网络底座** — 规则分流、延迟测速、系统代理、TUN 虚拟网卡、内置 Mozilla + Windows 双根证书库、多路容灾订阅导入、核心意外断连自动自愈，以及完全独立的 Rust **`VeilHelperService`**。
- **零黑框纯 Win32 FFI 系统隐私对齐** — 直调 `advapi32` / `kernel32` / `user32`（`SendNotifyMessageW` 异步零阻塞）/ `dnsapi`，静默对齐 Windows 时区、GeoID、区域格式、首选语言排序与 `TZ`/`LANG` 环境变量，零黑框闪烁、支持初始快照一键还原。Android 免 Root 端提供原生系统 Intent 一键直达「日期与时区」「系统语言」设置。
- **Identity Studio 隐私隔离身份工坊（28 国 + OpenStreetMap）** — 随代理出口自动生成与所在地区一致的隐私占位资料、真实街道邮编坐标与按身份隔离的账号管理库，避免向不信任站点暴露真实个人资料。
- **内置多源免配临时邮箱与 OTP 雷达** — 保护真实个人邮箱免受垃圾邮件与跨站画像关联，支持 `TempMail.io` / `Maildrop.cc` / `GuerrillaMail` 自动容灾、实时提取验证码，支持单个删除与一键清空旧邮箱。
- **独立 C++ 内核级隔离浏览器（`VeilBrowser.exe`）** — 基于 Camoucat / Camoufox 内核级反追踪容器：WebRTC 锁死出口 IP、阻断 IPv6 泄漏、远端 DNS、时区/经纬度/语言热同步、本地代理鉴权透传，每个身份拥有完全独立的 Cookie 与本地存储容器。
- **100% 开源透明、纯本地存储、无任何广告**，采用 GPL-3.0 协议。

## 与普通代理客户端的区别

普通代理软件只隐藏了你的 IP，却让系统元数据、浏览器指纹与真实邮箱持续暴露在追踪器之下。Veil 将四层隐私防护打通成一套闭环：

| 隐私防护面 | 普通代理客户端 | Veil |
| :--- | :--- | :--- |
| **网络与 DNS 隐私** | 仅转发 IP；同名系统服务常与其它客户端互相冲突掉线 | 独立 **`VeilHelperService`** + 断连自愈 + 多路容灾订阅导入 + 远端 DNS 与 IPv6 防泄漏 |
| **操作系统元数据** | 无防护——宿主机时区、地区与语言直接暴露真实位置 | **纯 Win32 FFI 零黑框引擎**：一键静默对齐时区、GeoID、Locale 与环境变量，随时还原；Android 一键直达系统日期/语言设置 |
| **浏览器追踪指纹** | 依赖普通浏览器或易被识破的 JS 隐私插件 | **内置单文件 `VeilBrowser.exe`**（C++ 内核级）：WebRTC 锁定、Canvas/WebGL/Audio/字体防追踪、独立容器与代理鉴权透传 |
| **真实身份隔离** | 经常被迫填写或复用真实姓名、住址与账号 | **Identity Studio**：28 国隐私占位档案 + OpenStreetMap 实景坐标 + 按身份隔离账号库 |
| **邮箱防关联** | 需反复切网页找免登邮箱，容易失效或误填真实邮箱 | **内置多源临时邮箱**：实时自动提验证码，支持随时删除旧邮箱与一键清空 |
| **遥测与设计克制** | 杂乱花哨皮肤或隐藏统计上报 | **黑白灰极简设计系统**，零遥测、零广告、原生 **7 国语言** |

## 下载安装

前往 [GitHub Releases](https://github.com/crick137/Veil/releases/latest) 直接下载对应平台成品：

| 平台 | 安装包 | 说明 |
| :--- | :--- | :--- |
| **Windows 10 / 11 (x64)** | [`Veil-v1.0.0-windows-x64-installer.exe`](https://github.com/crick137/Veil/releases/latest/download/Veil-v1.0.0-windows-x64-installer.exe) | 自解压 `.exe` 安装包，内置 `Veil.exe`、`VeilHelperService.exe`、`VeilBrowser.exe` 与 `FlClashCore.exe`。 |
| **Windows 10 / 11 (x64)** | [`Veil-v1.0.0-windows-x64.zip`](https://github.com/crick137/Veil/releases/latest/download/Veil-v1.0.0-windows-x64.zip) | 绿色便携压缩包，解压后双击 `Veil.exe` 即用。 |
| **Android (arm64-v8a)** | [`Veil-v1.0.0-android-arm64.apk`](https://github.com/crick137/Veil/releases/latest/download/Veil-v1.0.0-android-arm64.apk) | 免 Root 正式签名版 APK（已通过 APK Signature Scheme v2 校验）。 |
| **校验文件** | [`SHA256SUMS.txt`](https://github.com/crick137/Veil/releases/latest/download/SHA256SUMS.txt) | 全部发布资产的 SHA-256 完整性校验清单。 |

> **Windows 虚拟网卡（TUN）提示**：首次开启虚拟网卡时同意一次独立 `VeilHelperService` 安装即可；请勿与其它代理软件同时开启虚拟网卡，避免争夺系统路由表。

## 真实截图

<table>
  <tr>
    <td><img src="docs/screenshots/identity-studio.png" alt="身份工坊与系统隐私对齐" /></td>
    <td><img src="docs/screenshots/proxies.png" alt="黑白灰节点矩阵" /></td>
  </tr>
  <tr>
    <td align="center"><strong>Identity Studio · Win32 FFI 系统隐私对齐与内置临时邮箱</strong></td>
    <td align="center"><strong>Proxies · 高密度极简节点矩阵与延迟探测</strong></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/dashboard.png" alt="Veil 仪表盘" /></td>
    <td><img src="docs/screenshots/identity-zh.png" alt="简体中文界面实景" /></td>
  </tr>
  <tr>
    <td align="center"><strong>Dashboard · 实时吞吐与服务状态监控</strong></td>
    <td align="center"><strong>原生 7 国语言实时切换（简体中文实景预览）</strong></td>
  </tr>
</table>

## 透明的隐私与平台边界

- **Windows 宿主机硬件层**：系统环境对齐仅作用于软件层时区、GeoID、区域格式、语言优先级与环境变量，**不会**篡改主板序列号、网卡 MAC 或 Windows `MachineGuid`。网页反追踪请直接使用内置 `VeilBrowser.exe`；需隔离原生客户端硬件标识时请使用独立虚拟机。
- **Android 免 Root 沙箱**：未 Root 时 Android 系统不允许应用后台静默修改全局时钟或硬件码。Android 版提供完整 VPN 代理、身份隔离工坊、内置临时邮箱以及一键直达系统「日期与时区」「系统语言」设置的原生入口。
- **隐私占位号码**：生成的各国号码严格符合当地编号格式，仅用于保护个人隐私的表单与本地化测试，不具备真实运营商短信接码能力（邮箱验证码已原生内置）。

## 从源码构建

依赖环境：[Flutter](https://docs.flutter.dev/get-started/install) (3.32+)、[Rust](https://rustup.rs/) (stable)、Visual Studio 2022 C++ 桌面组件（Windows）、Python 3.11+ 与 PyInstaller（`sidecar/veil_browser`）、Android SDK / NDK（Android）。

```bash
git clone https://github.com/crick137/Veil.git
cd Veil
flutter pub get

# 1. 运行 Dart、证书库与纯 Win32 FFI 测试
flutter test test/identity_hub_test.dart test/core/desktop/helper_service_key_test.dart

# 2. 构建独立 Rust 服务 VeilHelperService（Windows）
cd services/helper
cargo test --features windows-service
cargo build --release --features windows-service

# 3. 构建独立隔离浏览器 VeilBrowser.exe（Windows）
cd ../../sidecar/veil_browser
pip install -r requirements.txt
pyinstaller --noconfirm --clean VeilBrowser.spec

# 4. 构建 Windows x64 与 Android arm64 正式包
cd ../..
flutter build windows --release --dart-define=APP_ENV=stable
flutter build apk --release --target-platform android-arm64 --dart-define=APP_ENV=stable
```

## 免责声明

> **下载、编译或运行本软件前，请务必完整阅读以下条款：**

1. **隐私保护与合法用途限定**：Veil 专为个人数字隐私保护、反跨站追踪研究、跨区域软件本地化测试（i18n/L10n QA）与经授权的安全评估而设计。
2. **严禁违法违规**：严禁将本软件用于诈骗、身份冒用、批量注册滥用、垃圾信息发送、未经授权的入侵或任何违反所在地法律法规及第三方服务条款的行为。
3. **责任自负**：身份工坊生成的资料为合成隐私占位数据，临时邮箱调用公开收件接口；用户须对自身配置、使用以及接入的任何第三方代理服务器独立承担全部法律与合规责任。
4. **无担保免责**：本软件按**「现状」（AS IS）**提供，不附带任何明示或暗示担保；在任何情况下，作者及贡献者均不对因使用或无法使用本软件引发的任何直接或间接损失承担责任。

## 支持与开源协议

如果 Veil 帮助保护了你的隐私，欢迎点亮 Star 让更多人看到；问题反馈与建议请提交至 [GitHub Issues](https://github.com/crick137/Veil/issues)。

本项目基于 [GPL-3.0 协议](LICENSE)开源。
