<div align="center">
  <img src="assets/veil-logo.png" alt="Veil Logo" width="112" height="112" />
  <h1>Veil</h1>
  <p><strong>Nacido para la privacidad. Proxy multiplataforma, escudo de metadatos del SO y estación de identidad aislada (cero telemetría, sin anuncios)</strong></p>
  <p>
    <a href="../README.md">English</a> &middot;
    <a href="../README.zh-CN.md">简体中文</a> &middot;
    <a href="README.ja.md">日本語</a> &middot;
    <a href="README.ko.md">한국어</a> &middot;
    <a href="README.ru.md">Русский</a> &middot;
    <a href="README.fr.md">Français</a> &middot;
    <a href="README.es.md"><strong>Español</strong></a>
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
  <img alt="Demo de Veil: cambio de nodo proxy, generación de identidad, sincronización OS Win32 FFI y navegador C++ aislado" src="assets/demo.gif" width="94%" />
</p>

---

## Descripción general

La mayoría de los clientes proxy solo cambian la dirección IP de salida. Aunque cambies de nodo a Tokio, Londres o San Francisco, la zona horaria del sistema, el GeoID, la configuración regional, la caché DNS, la dirección WebRTC y la huella del navegador siguen revelando tu entorno real.

**Veil** integra cuatro capas técnicas dentro de una interfaz monocromática minimalista de alto contraste:

1. **Capa de red**: núcleo Mihomo con interfaz virtual TUN, servicio de Windows completamente aislado (`VeilHelperService`), recuperación automática tras desconexiones inesperadas y almacén integrado de certificados raíz Mozilla + Windows.
2. **Capa del sistema operativo**: **motor Win32 FFI puro sin ventanas de consola** (cero `cmd.exe` / `powershell.exe`). Sincroniza silenciosamente zona horaria, GeoID, locale, orden de idiomas y variables `TZ`/`LANG` con restauración en un clic mediante instantánea inicial.
3. **Capa de navegador aislado**: ejecutable complementario C++ `VeilBrowser.exe` (basado en Camoucat/Camoufox) con suplantación a nivel de motor: bloqueo de IP WebRTC, bloqueo de fugas IPv6, DNS remoto, geolocalización, zona horaria, idioma en tiempo real, paso de credenciales proxy locales y perfiles persistentes aislados.
4. **Capa de identidad digital**: **Identity Studio**, motor de síntesis para 28 países respaldado por direcciones reales de OpenStreetMap (Photon + Nominatim) y buzón temporal multifuente integrado con extracción automática de códigos OTP y enlaces de verificación.

---

## Diferencias frente a los clientes proxy convencionales

| Capacidad | Clientes proxy comunes | Veil |
| :--- | :--- | :--- |
| **Enrutamiento y servicio** | Solo cambio de IP; conflictos frecuentes entre servicios compartidos | Núcleo Mihomo + **servicio aislado `VeilHelperService`** + autorrecuperación acotada |
| **Sincronización del SO** | Ninguna | **Motor Win32 FFI sin consola**: zona horaria, GeoID, locale, idiomas y restauración en un clic |
| **Navegación antidetección** | Navegador normal o extensiones JS detectables | **`VeilBrowser.exe` (motor C++)**: bloqueo WebRTC, Canvas/WebGL/Audio/fuentes y DNS aislado |
| **Identidades y direcciones** | Búsqueda manual externa | **Identity Studio**: 28 países + calles reales de OpenStreetMap + gestión de cuentas por perfil |
| **Correo temporal y OTP** | Sitios externos en pestañas aparte | **Buzón temporal multifuente integrado** + extracción automática de códigos OTP |
| **Plataformas e idiomas** | Soporte limitado | **Windows x64 + Android arm64 (sin Root)**, soporte nativo para **7 idiomas** |

---

## Capturas reales

![Veil Dashboard](screenshots/dashboard.png)
![Veil Identity Studio](screenshots/identity-studio.png)
![Veil Proxies](screenshots/proxies.png)

---

## Límites técnicos objetivos

- **Hardware del host Windows**: Veil alinea únicamente el entorno de software del SO y no altera números de serie de placa base, direcciones MAC ni `MachineGuid`.
- **Android sin Root**: el sandbox de Android impide a las aplicaciones sin Root cambiar silenciosamente la zona horaria global o identificadores de hardware. La app de Android ofrece enrutamiento VPN, Identity Studio, correo temporal integrado y accesos directos a la configuración del sistema.
- **Números telefónicos**: siguen los planes reales de numeración nacional para pruebas de formularios; no reciben SMS reales de operadores móviles (la recepción de códigos OTP por correo está integrada).

---

## Aviso legal y exención de responsabilidad (Disclaimer)

1. **Finalidad prevista**: **Veil** es una herramienta de código abierto orientada a la investigación técnica de redes, protección de la privacidad, pruebas de localización de software (i18n/L10n QA) e investigación de seguridad autorizada.
2. **Usos prohibidos**: queda estrictamente prohibido utilizar este software para fraudes, suplantación de identidad, acceso no autorizado, abuso automatizado o cualquier actividad que infrinja las leyes locales, nacionales o internacionales y los términos de terceros.
3. **Responsabilidad del usuario**: el usuario asume toda la responsabilidad legal y ética por el uso, modificación o distribución de este software y de los servidores proxy de terceros a los que se conecte.
4. **Sin garantía**: este software se proporciona **«TAL CUAL» (AS IS)**, sin garantía de ningún tipo. En ningún caso los autores o colaboradores serán responsables de daños directos o indirectos derivados de su uso.

---

## Licencia

Distribuido bajo la licencia **GNU General Public License v3.0 (GPL-3.0)** — consulta [LICENSE](../LICENSE).
