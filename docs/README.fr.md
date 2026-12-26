<div align="center">
  <img src="assets/veil-logo.png" alt="Veil Logo" width="112" height="112" />
  <h1>Veil</h1>
  <p><strong>Né pour la vie privée. Proxy multiplateforme, protection des métadonnées système et station d'identité isolée (zéro télémétrie, sans publicité)</strong></p>
  <p>
    <a href="../README.md">English</a> &middot;
    <a href="../README.zh-CN.md">简体中文</a> &middot;
    <a href="README.ja.md">日本語</a> &middot;
    <a href="README.ko.md">한국어</a> &middot;
    <a href="README.ru.md">Русский</a> &middot;
    <a href="README.fr.md"><strong>Français</strong></a> &middot;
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
  <img alt="Démo Veil : changement de sortie proxy, génération d'identité, synchronisation OS Win32 FFI et navigateur C++ isolé" src="assets/demo.gif" width="94%" />
</p>

---

## Présentation

La plupart des clients proxy se contentent de changer l'adresse IP de sortie. Même connecté à Tokyo, Londres ou San Francisco, le fuseau horaire du système, le GeoID, la langue, le cache DNS, l'adresse WebRTC et l'empreinte du navigateur continuent d'exposer votre environnement réel.

**Veil** unifie quatre couches techniques dans une interface monochrome épurée à fort contraste :

1. **Couche réseau** : moteur Mihomo avec interface virtuelle TUN, service système Windows isolé `VeilHelperService`, récupération automatique en cas de déconnexion du noyau et magasin de certificats racines Mozilla + Windows intégré.
2. **Couche système d'exploitation** : **moteur Win32 FFI pur sans fenêtre console** (zéro `cmd.exe` / `powershell.exe`). Aligne silencieusement le fuseau horaire, le GeoID, la locale, la priorité des langues et les variables `TZ`/`LANG`, avec restauration en un clic depuis un instantané initial.
3. **Couche navigateur isolé** : exécutable compagnon C++ `VeilBrowser.exe` (basé sur Camoucat/Camoufox) offrant un masquage au niveau du moteur : verrouillage IP WebRTC, blocage des fuites IPv6, DNS distant, géolocalisation, fuseau horaire, langue, transmission des identifiants proxy locaux et profils persistants isolés.
4. **Couche identité numérique** : **Identity Studio**, moteur de synthèse pour 28 pays adossé aux coordonnées réelles OpenStreetMap (Photon + Nominatim) et boîte mail jetable multi-fournisseurs intégrée avec extraction automatique des codes OTP et liens de vérification.

---

## Différences clés par rapport aux clients proxy classiques

| Domaine | Clients proxy classiques | Veil |
| :--- | :--- | :--- |
| **Routage & stabilité** | Tunnel IP uniquement ; conflits fréquents de services partagés | Cœur Mihomo + **service dédié `VeilHelperService`** + reconnexion automatique bornée |
| **Synchronisation OS** | Aucune | **Win32 FFI pur sans console** : fuseau horaire, GeoID, locale, langues + restauration en un clic |
| **Navigation anti-détection** | Navigateur standard ou extensions JS détectables | **`VeilBrowser.exe` (moteur C++)** : WebRTC verrouillé, Canvas/WebGL/Audio/polices et DNS isolés |
| **Identités & adresses** | Recherche manuelle externe | **Identity Studio** : 28 pays + vraies rues OpenStreetMap + coffre de comptes par identité |
| **Email jetable & OTP** | Sites web externes séparés | **Boîte temporaire multi-sources intégrée** + extraction automatique des codes OTP |
| **Plateformes & langues** | Interface souvent limitée | **Windows x64 + Android arm64 (sans Root)**, interface complète en **7 langues** |

---

## Captures d'écran réelles

![Veil Dashboard](screenshots/dashboard.png)
![Veil Identity Studio](screenshots/identity-studio.png)
![Veil Proxies](screenshots/proxies.png)

---

## Limites techniques objectives

- **Matériel hôte Windows** : Veil synchronise uniquement les paramètres logiciels du système et ne modifie jamais les numéros de série matériels, adresses MAC ou `MachineGuid`.
- **Android sans Root** : le bac à sable Android interdit aux applications sans Root de modifier silencieusement le fuseau horaire global ou les identifiants matériels. La version Android inclut le routage VPN, Identity Studio, la messagerie temporaire intégrée et des raccourcis vers les paramètres système.
- **Numéros de téléphone** : générés selon les plans de numérotation nationaux réels pour les tests de formulaires ; ils ne reçoivent pas de SMS opérateur réels (la réception OTP par email est intégrée).

---

## Clause de non-responsabilité (Disclaimer)

1. **Usage prévu** : **Veil** est un outil open-source destiné à la recherche réseau, à la protection de la vie privée, aux tests de localisation logicielle (i18n/L10n QA) et aux études de sécurité autorisées.
2. **Usages interdits** : toute utilisation illégale (fraude, usurpation d'identité, accès non autorisé, abus automatisé ou violation des lois applicables et des conditions de tiers) est strictement proscrite.
3. **Responsabilité de l'utilisateur** : l'utilisateur assume l'entière responsabilité légale de l'utilisation, de la modification ou de la redistribution de ce logiciel ainsi que des serveurs proxy tiers utilisés.
4. **Absence de garantie** : ce logiciel est fourni **« EN L'ÉTAT » (AS IS)** sans aucune garantie explicite ou implicite. Les auteurs ne sauraient être tenus responsables de tout dommage direct ou indirect.

---

## Licence

Distribué sous licence **GNU General Public License v3.0 (GPL-3.0)** — voir [LICENSE](../LICENSE).
