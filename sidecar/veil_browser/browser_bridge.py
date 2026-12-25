"""Standalone C++ Camoucat Anti-Detect Browser Sidecar for Veil.

Invoked by Veil's native Identity Studio:
    VeilBrowser.exe --spec <path/to/launch_spec.json>
"""

from __future__ import annotations

import argparse
import asyncio
import ctypes
import json
import logging
import os
import platform
import random
import sys
import traceback
from pathlib import Path
from typing import Any, Dict, Optional, Tuple
from urllib.parse import unquote, urlsplit, urlunsplit


def _setup_logging(log_file: Path) -> logging.Logger:
    log_file.parent.mkdir(parents=True, exist_ok=True)
    logger = logging.getLogger("veil_browser_bridge")
    logger.setLevel(logging.INFO)
    if not logger.handlers:
        fh = logging.FileHandler(log_file, encoding="utf-8")
        fh.setFormatter(logging.Formatter("%(asctime)s [%(levelname)s] %(message)s"))
        logger.addHandler(fh)
    return logger


def detect_host_os_family() -> str:
    sys_name = platform.system().lower()
    if "windows" in sys_name:
        return "windows"
    if "darwin" in sys_name:
        return "macos"
    return "linux"


def extract_camou_config(env: Dict[str, str]) -> Dict[str, Any]:
    numbered = []
    for k, v in env.items():
        if k.startswith("CAMOU_CONFIG_"):
            suffix = k[len("CAMOU_CONFIG_") :]
            if suffix.isdigit():
                numbered.append((int(suffix), v))
    if numbered:
        numbered.sort(key=lambda item: item[0])
        return json.loads("".join(v for _, v in numbered))
    if env.get("CAMOU_CONFIG"):
        return json.loads(env["CAMOU_CONFIG"])
    return {}


def inject_camou_config(env: Dict[str, str], config: Dict[str, Any]) -> Dict[str, str]:
    cleaned = {k: v for k, v in env.items() if not k.startswith("CAMOU_CONFIG")}
    raw = json.dumps(config, separators=(",", ":"), ensure_ascii=False)
    chunk_size = 2047 if platform.system().lower() == "windows" else 32767
    for idx, pos in enumerate(range(0, len(raw), chunk_size), start=1):
        cleaned[f"CAMOU_CONFIG_{idx}"] = raw[pos : pos + chunk_size]
    return cleaned


def _host_logical_screen_size() -> Optional[Tuple[int, int]]:
    if platform.system().lower() != "windows":
        return None
    try:
        user32 = ctypes.windll.user32
        w = int(user32.GetSystemMetrics(0))
        h = int(user32.GetSystemMetrics(1))
        if 800 <= w <= 7680 and 600 <= h <= 4320:
            return w, h
    except Exception:
        pass
    return None


def align_window_and_screen_cfg(cfg: Dict[str, Any]) -> None:
    """Ensure full-screen/maximized browser fills 100% viewport and keeps innerWidth <= screen.width."""
    for k in ("window.outerWidth", "window.outerHeight", "window.innerWidth", "window.innerHeight"):
        cfg.pop(k, None)
    host_sz = _host_logical_screen_size()
    if host_sz:
        hw, hh = host_sz
        cur_w = int(cfg.get("screen.width") or 0)
        cur_h = int(cfg.get("screen.height") or 0)
        if cur_w < hw or cur_h < hh:
            cfg["screen.width"] = max(cur_w, hw)
            cfg["screen.height"] = max(cur_h, hh)
            cfg["screen.availWidth"] = cfg["screen.width"]
            cfg["screen.availHeight"] = max(600, cfg["screen.height"] - 48)


def build_proxy_config(spec: Dict[str, Any]) -> Tuple[Dict[str, str], str]:
    """Build Playwright proxy dict supporting optional local mixed-port auth without leaking secrets in logs."""
    raw_url = str(spec.get("proxy_url") or "http://127.0.0.1:7890").strip()
    username = str(spec.get("proxy_username") or "").strip()
    password = str(spec.get("proxy_password") or "").strip()

    parsed = urlsplit(raw_url)
    if parsed.username and not username:
        username = unquote(parsed.username)
    if parsed.password and not password:
        password = unquote(parsed.password)

    host = parsed.hostname or "127.0.0.1"
    scheme = parsed.scheme or "http"
    netloc = f"{host}:{parsed.port}" if parsed.port else host
    sanitized_server = urlunsplit((scheme, netloc, parsed.path or "", "", ""))

    proxy_cfg: Dict[str, str] = {"server": sanitized_server}
    if username:
        proxy_cfg["username"] = username
        proxy_cfg["password"] = password
    return proxy_cfg, sanitized_server


def apply_locale_to_camou_cfg(cfg: Dict[str, Any], locale: str) -> None:
    """Keep frozen Camoucat profile locale/languages strictly aligned when an identity's locale changes."""
    clean = (locale or "en-US").strip().replace("_", "-")
    parts = [p for p in clean.split("-") if p]
    lang = parts[0].lower() if parts else "en"
    region = parts[1].upper() if len(parts) > 1 else ("US" if lang == "en" else lang.upper())
    full_tag = f"{lang}-{region}"

    langs = [full_tag]
    if lang not in langs:
        langs.append(lang)
    if lang != "en":
        langs.extend(["en-US", "en"])

    cfg["locale:language"] = lang
    cfg["locale:region"] = region
    cfg["navigator.language"] = full_tag
    cfg["navigator.languages"] = langs


def build_hardened_firefox_prefs(accept_languages: str = "") -> Dict[str, Any]:
    prefs: Dict[str, Any] = {
        "network.dns.disableIPv6": True,
        "network.proxy.socks_remote_dns": True,
        "network.trr.mode": 5,
        "media.peerconnection.ice.default_address_only": True,
        "media.peerconnection.ice.no_host": True,
        "media.peerconnection.ice.proxy_only_if_behind_proxy": True,
        "geo.enabled": True,
        "geo.prompt.testing": True,
        "geo.prompt.testing.allow": True,
        "dom.battery.enabled": False,
        "privacy.resistFingerprinting": False,
    }
    if accept_languages:
        prefs["intl.accept_languages"] = accept_languages
    return prefs


def install_fast_gpu_cache(cache_dir: Path) -> None:
    try:
        import camoucore.camoucat.host_rendering as hr

        if getattr(hr, "_apex_gpu_cached", False):
            return
        cache_dir.mkdir(parents=True, exist_ok=True)
        cache_file = cache_dir / "host_gpu_cache.json"
        orig_probe = hr._probe_host_gpu

        def _cached_probe(executable_path: str, headless: bool, env: Any, prefs: Any) -> Any:
            if cache_file.exists():
                try:
                    saved = json.loads(cache_file.read_text(encoding="utf-8"))
                    if isinstance(saved, list) and len(saved) == 2:
                        return (str(saved[0]), str(saved[1]))
                    if saved is None:
                        return None
                except Exception:
                    pass
            res = orig_probe(executable_path, headless, env, prefs)
            try:
                cache_file.write_text(
                    json.dumps(list(res) if res is not None else None, ensure_ascii=False),
                    encoding="utf-8",
                )
            except Exception:
                pass
            return res

        hr._probe_host_gpu = _cached_probe  # type: ignore[assignment]
        hr._apex_gpu_cached = True  # type: ignore[attr-defined]
    except Exception:
        pass


async def run_browser(spec: Dict[str, Any], logger: logging.Logger) -> int:
    try:
        from camoucat.utils import launch_options
    except ImportError:
        from camoufox.utils import launch_options
    from playwright.async_api import async_playwright

    profile_dir = Path(spec["profile_dir"])
    firefox_dir = profile_dir / "firefox_profile"
    firefox_dir.mkdir(parents=True, exist_ok=True)
    camou_cfg_path = profile_dir / "camou_config.json"

    install_fast_gpu_cache(profile_dir.parent)

    proxy_cfg, safe_proxy_url = build_proxy_config(spec)
    target_url = str(spec.get("url") or "https://www.browserscan.net/")
    exit_ip = str(spec.get("exit_ip") or "").strip()
    locale = str(spec.get("locale") or "en-US").strip()
    tz = str(spec.get("timezone") or "America/Los_Angeles").strip()
    lat = float(spec.get("latitude") or 34.0522)
    lon = float(spec.get("longitude") or -118.2437)

    lang_base = locale.split("-")[0] if "-" in locale else locale
    accept_lang = f"{locale},{lang_base},en-US,en" if lang_base != "en" else f"{locale},en"
    hardened_prefs = build_hardened_firefox_prefs(accept_languages=accept_lang)
    host_os = detect_host_os_family()

    logger.info(
        "Launching Camoucat browser id=%s ip=%s tz=%s locale=%s proxy=%s auth=%s url=%s",
        spec.get("identity_id"),
        exit_ip,
        tz,
        locale,
        safe_proxy_url,
        "yes" if "username" in proxy_cfg else "no",
        target_url,
    )

    if camou_cfg_path.exists():
        frozen_cfg = json.loads(camou_cfg_path.read_text(encoding="utf-8"))
        if exit_ip:
            frozen_cfg["webrtc:ipv4"] = exit_ip
        frozen_cfg.pop("webrtc:ipv6", None)
        frozen_cfg["timezone"] = tz
        frozen_cfg["geolocation:latitude"] = lat
        frozen_cfg["geolocation:longitude"] = lon
        apply_locale_to_camou_cfg(frozen_cfg, locale)
        align_window_and_screen_cfg(frozen_cfg)
        camou_cfg_path.write_text(json.dumps(frozen_cfg, indent=2, ensure_ascii=False), encoding="utf-8")
        opts = launch_options(
            os=host_os,
            locale=locale,
            proxy=proxy_cfg,
            humanize=True,
            headless=False,
            firefox_user_prefs=hardened_prefs,
        )
    else:
        geoip_arg: Any = exit_ip if exit_ip and exit_ip != "0.0.0.0" else False
        opts = launch_options(
            os=host_os,
            geoip=geoip_arg,
            locale=locale,
            proxy=proxy_cfg,
            humanize=True,
            headless=False,
            firefox_user_prefs=hardened_prefs,
        )
        frozen_cfg = extract_camou_config(opts.get("env", {}))
        frozen_cfg["geolocation:latitude"] = lat
        frozen_cfg["geolocation:longitude"] = lon
        frozen_cfg["geolocation:accuracy"] = round(random.uniform(18.0, 58.0), 1)
        frozen_cfg["timezone"] = tz
        if exit_ip:
            frozen_cfg["webrtc:ipv4"] = exit_ip
        frozen_cfg.pop("webrtc:ipv6", None)
        apply_locale_to_camou_cfg(frozen_cfg, locale)
        align_window_and_screen_cfg(frozen_cfg)
        camou_cfg_path.write_text(json.dumps(frozen_cfg, indent=2, ensure_ascii=False), encoding="utf-8")

    opts["env"] = inject_camou_config(opts.get("env", {}), frozen_cfg)
    opts.pop("user_data_dir", None)
    opts.pop("viewport", None)

    async with async_playwright() as pw:
        ctx = await pw.firefox.launch_persistent_context(
            str(firefox_dir),
            no_viewport=True,
            **opts,
        )
        try:
            page = ctx.pages[0] if ctx.pages else await ctx.new_page()
            try:
                await page.goto(target_url, wait_until="domcontentloaded", timeout=30000)
            except Exception as nav_exc:
                logger.warning("Initial navigation warning: %s", nav_exc)

            close_evt = asyncio.Event()
            ctx.on("close", lambda *_: close_evt.set())
            await close_evt.wait()
        finally:
            try:
                await ctx.close()
            except Exception:
                pass
    logger.info("Browser session ended cleanly.")
    return 0


def main() -> int:
    import multiprocessing

    multiprocessing.freeze_support()

    # Support camoucore spawning `[sys.executable, "-m", "camoucore.camoucat.host_rendering"]` inside frozen EXE
    if len(sys.argv) >= 3 and sys.argv[1] == "-m":
        import runpy

        mod_name = sys.argv[2]
        sys.argv = [mod_name, *sys.argv[3:]]
        runpy.run_module(mod_name, run_name="__main__", alter_sys=True)
        return 0

    parser = argparse.ArgumentParser(description="Veil Camoucat Browser Bridge")
    parser.add_argument("--spec", required=True, help="Path to launch_spec.json")
    args = parser.parse_args()

    spec_path = Path(args.spec)
    if not spec_path.exists():
        sys.stderr.write(f"Spec file not found: {spec_path}\n")
        return 2

    spec = json.loads(spec_path.read_text(encoding="utf-8"))
    profile_dir = Path(spec.get("profile_dir") or spec_path.parent)
    logger = _setup_logging(profile_dir / "bridge.log")
    try:
        return asyncio.run(run_browser(spec, logger))
    except Exception:
        logger.error("Fatal error launching browser:\n%s", traceback.format_exc())
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
