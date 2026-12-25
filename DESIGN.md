# Veil — Design System Specification (`DESIGN.md`)

## 1. Surface Mode & Brand Identity
- **Product Name**: **Veil** (Network Routing & Isolated Identity Workstation)
- **Surface Mode**: `Operate` (precision desktop & mobile control plane — high information clarity, fast scannability, zero decorative noise)
- **Visual Language**: **Monochrome Black / White / Gray Minimalism** inspired by structural principles from Linear, Vercel, and Raycast (strictly principles — zero proprietary cloning).
- **Hard Bans**:
  1. Zero decorative gradients, radial glow blobs, or scalloped Material You "cookie" shapes.
  2. Zero gratuitous glassmorphism over cluttered surfaces.
  3. Zero nested decorative card-inside-card stacking.
  4. Zero candy-colored icon badges or arbitrary rainbow accents. Color is earned exclusively for semantic telemetry (`success`, `warning`, `error`).

## 2. Monochrome Token Scale

### Dark Mode (Obsidian — Default)
| Token Role | Hex | Usage |
|---|---|---|
| `surface` (canvas) | `#09090B` | Root page backdrop |
| `surfaceContainerLowest` (chrome/sidebar) | `#0C0C0F` | Desktop navigation sidebar |
| `surfaceContainerLow` | `#0F0F13` | Subtle secondary regions |
| `surfaceContainer` (card/panel) | `#111114` | Primary cards, grouped list containers, proxy tiles |
| `surfaceContainerHigh` (elevated block) | `#18181D` | Nested controls, hover plates, segmented tracks |
| `surfaceContainerHighest` (inset) | `#222229` | Inputs, inactive switch tracks, neutral chips |
| `primary` | `#FAFAFA` | Primary CTA background, active selection border/indicator |
| `onPrimary` | `#09090B` | High-contrast ink on primary CTA |
| `primaryContainer` | `#23232A` | Subtle tonal active plates |
| `onPrimaryContainer` | `#F4F4F5` | Text/icons on primaryContainer |
| `onSurface` | `#F4F4F5` | Primary typography (>= 16:1 contrast on `#111114`) |
| `onSurfaceVariant` | `#8E8E98` | Secondary labels, captions (>= 5.4:1 contrast on `#111114`) |
| `outlineVariant` | `#222228` | 1px hairline structural card, sidebar, and row borders |
| `outline` | `#3A3A44` | Strong control borders, focus / active outlines |
| `success` / `onSuccess` | `#22C55E` / `#052E16` | Running status, low latency, residential purity |
| `warning` / `onWarning` | `#EAB308` / `#422006` | Medium latency, warnings |
| `error` / `onError` | `#EF4444` / `#FFFFFF` | Errors, destructive actions, timeouts |

### Light Mode (Porcelain)
| Token Role | Hex | Usage |
|---|---|---|
| `surface` | `#FFFFFF` | Root page backdrop |
| `surfaceContainerLowest` (chrome/sidebar) | `#FAFAFA` | Desktop navigation sidebar |
| `surfaceContainer` (card/panel) | `#FAFAFA` | Primary panels with 1px `#E4E4E7` hairline border |
| `surfaceContainerHigh` | `#F4F4F5` | Controls and segmented rails |
| `surfaceContainerHighest` | `#EAEAEF` | Inputs and inactive switch tracks |
| `primary` / `onPrimary` | `#111113` / `#FFFFFF` | Primary CTA and active accents |
| `onSurface` / `onSurfaceVariant` | `#09090B` / `#6E6E77` | High-contrast dark ink |
| `outlineVariant` / `outline` | `#E4E4E7` / `#A1A1AA` | Hairline structural borders |

## 3. Geometry, Radii & Borders
- **Card / Panel Radius**: `10px` desktop, `12px` mobile (`DashboardCorner.desktopCard = 10`, `AppCorner.listGroup = 10`).
- **Inner Block / Control Radius**: `8px` (`AppCorner.md = 8`, `DashboardCorner.block = 8`).
- **Button / Chip / Badge Radius**: `6px` (`AppCorner.sm = 6`, `DashboardCorner.badge = 6`) — eliminates oversized pill blobs.
- **Dialog Radius**: `12px` (`AppCorner.alert = 12`).
- **Hairline Borders**: Every top-level `Card`, `DashboardCard`, grouped `ListItem` container, `OutlinedButton`, `Chip`, and `AlertDialog` renders a crisp `1.0px` `outlineVariant` border (`1.5px` `primary` border on selected `ProxyCard`).

## 4. Typography & Rhythm
- **UI Sans**: System geometric sans (`Segoe UI Variable` / `Microsoft YaHei UI` on Windows, `Roboto` / `Noto Sans CJK` on Android) with disciplined weights (`400` body, `500` labels, `600` headings, `-0.3px` tight tracking on titles).
- **Technical Monospace**: `JetBrainsMono` with `tabular-nums` for IP addresses, port numbers, throughput speeds, latency (`ms`), OTP codes, and email addresses.
- **Density**: Compact, calm breathing room (`16–18px` card padding, `12px` grid gaps, `40px` sidebar nav rows).

## 5. Component Specifications
- **Sidebar**: Crisp `VEIL` geometric emblem + tracked wordmark header, hairline vertical divider, `6px` nav rows with `2px` high-contrast left active bar.
- **Dashboard Hero**: Bordered obsidian telemetry panel with subtle 1px dot-matrix accent (replacing cookie/glow blobs), crisp rounded-square monochrome power control (`12px` radius + live emerald indicator dot when active).
- **Switches**: Compact `44x24` precision toggle (`1px` hairline border when off, pure white track with obsidian thumb when on).
- **Outbound Mode Bar**: `8px` segmented rail with `6px` monochrome active plate.
- **Identity Studio**: Integrated precision panel with zero preset domains, crisp monospace badges, bordered free-form accounts list, and instant temp mail console.
