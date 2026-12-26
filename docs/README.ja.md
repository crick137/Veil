<div align="center">
  <img src="assets/veil-logo.png" alt="Veil Logo" width="112" height="112" />
  <h1>Veil</h1>
  <p><strong>プライバシーのために生まれた、フルスタック・プロキシ＆OS環境保護・隔離アイデンティティワークステーション（ゼロテレメトリ・広告なし）</strong></p>
  <p>
    <a href="../README.md">English</a> &middot;
    <a href="../README.zh-CN.md">简体中文</a> &middot;
    <a href="README.ja.md"><strong>日本語</strong></a> &middot;
    <a href="README.ko.md">한국어</a> &middot;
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
  <img alt="Veil デモ：出口ノード切替・ローカルアイデンティティ生成・Win32 FFI OS同期・隔離C++ブラウザ起動" src="assets/demo.gif" width="94%" />
</p>

---

## 概要

一般的なプロキシクライアントはネットワークの出口 IP を切り替えるだけです。東京やロンドン、サンフランシスコのノードへ切り替えても、OS のタイムゾーン、GeoID、ロケール、DNS キャッシュ、ブラウザの WebRTC アドレス、Canvas/WebGL フィンガープリントはホスト側の真の環境を露出したままになります。

**Veil** は、ミニマルなモノクローム設計の中に 4 つのレイヤーを統合したクロスプラットフォーム・ワークステーションです。

1. **ネットワーク層**：Mihomo コア + 仮想 NIC（TUN）、独立サービス `VeilHelperService`、コア異常終了時の自動自己回復、Mozilla + Windows 統合ルート証明書を標準搭載。
2. **OS 環境同期層**：独自開発の**純粋 Win32 FFI ゼロコンソール同期エンジン**。`cmd.exe` や `powershell.exe` を一切起動せず、Windows のタイムゾーン、GeoID、ロケール、優先言語リスト、`TZ`/`LANG` 環境変数を静かに同期し、スナップショットからワンクリックで復元できます。
3. **ブラウザ隔離層**：C++ エンジンレベルで指紋を制御する独立サイドカー `VeilBrowser.exe`（Camoucat/Camoufox ベース）。WebRTC 出口 IP 固定、IPv6 リーク遮断、リモート DNS、位置情報、タイムゾーン、ロケール同期、ローカルプロキシ認証引き継ぎに対応。
4. **デジタルアイデンティティ層**：独自設計の **Identity Studio**。28 カ国のルールベース生成 + OpenStreetMap（Photon / Nominatim）の実在住所座標、さらにマルチプロバイダ対応の一時メールと OTP 認証コード自動抽出を内蔵。

---

## 一般的なプロキシクライアントとの違い

| 機能領域 | 一般的なプロキシクライアント | Veil |
| :--- | :--- | :--- |
| **ルーティングと安定性** | IP 転送のみ。同系クライアントとサービス名が衝突しやすい | Mihomo コア + **完全独立の `VeilHelperService`**（サービス名・レジストリ・FW ルール分離）+ 切断時の自動再接続 |
| **OS 環境の整合** | 非対応 | **純粋 Win32 FFI エンジン**（黒画面ゼロ）でタイムゾーン・GeoID・言語・環境変数を一括同期＆ワンクリック復元 |
| **アンチディテクト閲覧** | 通常ブラウザや検知されやすい JS 拡張に依存 | **C++ エンジン層 `VeilBrowser.exe`** により WebRTC・Canvas・WebGL・Audio・フォント・DNS をプロファイル単位で完全分離 |
| **アイデンティティ生成** | 外部サイトで手動検索 | **Identity Studio**：28 カ国ルール + OpenStreetMap 実在住所 + アイデンティティ別アカウント管理 |
| **使い捨てメール＆OTP** | 外部サービスを別タブで開く必要あり | **内蔵マルチソース一時メール**（自動フェイルオーバー）＋リアルタイム受信＆OTP/認証リンク自動抽出 |
| **UI と多言語対応** | テンプレート配色・言語対応が限定的 | 独自モノクローム UI、**Windows x64 / Android arm64（非 Root）**、**7 言語ネイティブ対応** |

---

## スクリーンショット

![Veil Dashboard](screenshots/dashboard.png)
![Veil Identity Studio](screenshots/identity-studio.png)
![Veil Proxies](screenshots/proxies.png)

---

## 技術的境界について

- **Windows ハードウェア識別子**：ソフトウェア層の地域・時刻・言語・ネットワーク環境を整合させますが、マザーボードのシリアル番号や MAC アドレス、Windows `MachineGuid` は安全のため書き換えません。
- **Android 非 Root 制限**：Android のセキュリティサンドボックスにより、非 Root アプリが OS 全体のタイムゾーンやハードウェア識別子をサイレント変更することはできません。Android 版では VPN ルーティング、アイデンティティ管理、一時メール受信、システム設定へのショートカットを提供します。
- **電話番号**：各国番号体系に準拠したテスト用フォーマット番号であり、実 SIM による SMS 受信機能は含みません（メール OTP 受信は標準内蔵）。

---

## 免責事項（Disclaimer）

1. **利用目的**：本ソフトウェアは、ネットワーク技術研究、プライバシー保護、多地域ソフトウェアのローカライズ検証（i18n/L10n QA）および合法的な環境テストを目的として公開されています。
2. **禁止事項**：不正アクセス、詐欺、なりすまし、不正な大量アカウント作成、法令または第三者サービスの利用規約に違反する一切の行為に本ソフトウェアを使用することを固く禁じます。
3. **利用者の責任**：本ソフトウェアの利用・改変・再配布および接続先ノードの選定に関する法的責任はすべて利用者本人が負うものとします。
4. **無保証**：本ソフトウェアは「現状のまま（AS IS）」で提供され、明示・黙示を問わずいかなる保証も行いません。本ソフトウェアの使用または使用不能から生じるいかなる損害についても、開発者および貢献者は一切の責任を負いません。

---

## ライセンス

**GNU General Public License v3.0 (GPL-3.0)** のもとで公開されています。詳細は [LICENSE](../LICENSE) をご覧ください。
