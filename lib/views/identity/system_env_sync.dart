import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/desktop/privilege.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:path/path.dart' as p;

import 'win32_env_ffi.dart';

/// Live snapshot of the host operating system's environment fingerprint.
class SystemEnvSnapshot {
  const SystemEnvSnapshot({
    required this.supported,
    this.windowsTimezone = '',
    this.geoId = 0,
    this.culture = '',
    this.languages = const [],
    this.envTz = '',
    this.envLang = '',
    this.capturedAt = '',
  });

  final bool supported;
  final String windowsTimezone;
  final int geoId;
  final String culture;
  final List<String> languages;
  final String envTz;
  final String envLang;
  final String capturedAt;

  String get primaryLanguage => languages.isNotEmpty ? languages.first : culture;

  Map<String, dynamic> toJson() => {
    'supported': supported,
    'windowsTimezone': windowsTimezone,
    'geoId': geoId,
    'culture': culture,
    'languages': languages,
    'envTz': envTz,
    'envLang': envLang,
    'capturedAt': capturedAt,
  };

  factory SystemEnvSnapshot.fromJson(Map<String, dynamic> m) =>
      SystemEnvSnapshot(
        supported: m['supported'] == true,
        windowsTimezone: (m['windowsTimezone'] ?? '').toString(),
        geoId: m['geoId'] is int
            ? m['geoId'] as int
            : int.tryParse((m['geoId'] ?? '0').toString()) ?? 0,
        culture: (m['culture'] ?? '').toString(),
        languages: [
          for (final l in (m['languages'] as List? ?? const [])) l.toString(),
        ],
        envTz: (m['envTz'] ?? '').toString(),
        envLang: (m['envLang'] ?? '').toString(),
        capturedAt: (m['capturedAt'] ?? '').toString(),
      );
}

class SystemEnvSyncResult {
  const SystemEnvSyncResult({
    required this.success,
    required this.timezoneApplied,
    required this.regionApplied,
    required this.languageApplied,
    required this.dnsFlushed,
    required this.message,
    this.current,
  });

  final bool success;
  final bool timezoneApplied;
  final bool regionApplied;
  final bool languageApplied;
  final bool dnsFlushed;
  final String message;
  final SystemEnvSnapshot? current;
}

/// Complete IANA Timezone -> Windows TimeZone ID lookup table.
const Map<String, String> ianaToWindowsTimezone = {
  // East & Southeast Asia
  'Asia/Shanghai': 'China Standard Time',
  'Asia/Chongqing': 'China Standard Time',
  'Asia/Harbin': 'China Standard Time',
  'Asia/Urumqi': 'China Standard Time',
  'Asia/Hong_Kong': 'China Standard Time',
  'Asia/Macau': 'China Standard Time',
  'Asia/Taipei': 'Taipei Standard Time',
  'Asia/Tokyo': 'Tokyo Standard Time',
  'Asia/Seoul': 'Korea Standard Time',
  'Asia/Singapore': 'Singapore Standard Time',
  'Asia/Kuala_Lumpur': 'Singapore Standard Time',
  'Asia/Manila': 'Singapore Standard Time',
  'Asia/Bangkok': 'SE Asia Standard Time',
  'Asia/Ho_Chi_Minh': 'SE Asia Standard Time',
  'Asia/Saigon': 'SE Asia Standard Time',
  'Asia/Jakarta': 'SE Asia Standard Time',
  'Asia/Kolkata': 'India Standard Time',
  'Asia/Calcutta': 'India Standard Time',
  'Asia/Dubai': 'Arabian Standard Time',
  'Asia/Riyadh': 'Arabian Standard Time',
  // North & South America
  'America/Los_Angeles': 'Pacific Standard Time',
  'America/Vancouver': 'Pacific Standard Time',
  'America/Phoenix': 'US Mountain Standard Time',
  'America/Denver': 'Mountain Standard Time',
  'America/Chicago': 'Central Standard Time',
  'America/Mexico_City': 'Central Standard Time (Mexico)',
  'America/New_York': 'Eastern Standard Time',
  'America/Toronto': 'Eastern Standard Time',
  'America/Detroit': 'Eastern Standard Time',
  'America/Anchorage': 'Alaskan Standard Time',
  'Pacific/Honolulu': 'Hawaiian Standard Time',
  'America/Sao_Paulo': 'E. South America Standard Time',
  'America/Argentina/Buenos_Aires': 'Argentina Standard Time',
  // Europe
  'Europe/London': 'GMT Standard Time',
  'Europe/Dublin': 'GMT Standard Time',
  'Europe/Lisbon': 'GMT Standard Time',
  'Europe/Berlin': 'W. Europe Standard Time',
  'Europe/Amsterdam': 'W. Europe Standard Time',
  'Europe/Zurich': 'W. Europe Standard Time',
  'Europe/Vienna': 'W. Europe Standard Time',
  'Europe/Rome': 'W. Europe Standard Time',
  'Europe/Stockholm': 'W. Europe Standard Time',
  'Europe/Oslo': 'W. Europe Standard Time',
  'Europe/Paris': 'Romance Standard Time',
  'Europe/Madrid': 'Romance Standard Time',
  'Europe/Brussels': 'Romance Standard Time',
  'Europe/Warsaw': 'Central European Standard Time',
  'Europe/Prague': 'Central European Standard Time',
  'Europe/Helsinki': 'FLE Standard Time',
  'Europe/Kyiv': 'FLE Standard Time',
  'Europe/Moscow': 'Russian Standard Time',
  'Europe/Istanbul': 'Turkey Standard Time',
  // Oceania & Africa
  'Australia/Sydney': 'AUS Eastern Standard Time',
  'Australia/Melbourne': 'AUS Eastern Standard Time',
  'Australia/Brisbane': 'E. Australia Standard Time',
  'Australia/Perth': 'W. Australia Standard Time',
  'Pacific/Auckland': 'New Zealand Standard Time',
  'Africa/Johannesburg': 'South Africa Standard Time',
  'UTC': 'UTC',
  'Etc/UTC': 'UTC',
};

/// Official Windows Geographic Location GeoID table (Win32 `GEOID`).
const Map<String, int> countryToWindowsGeoId = {
  'US': 244,
  'CN': 45,
  'TW': 237,
  'HK': 104,
  'MO': 151,
  'JP': 122,
  'KR': 134,
  'SG': 215,
  'MY': 167,
  'TH': 227,
  'VN': 251,
  'PH': 201,
  'ID': 111,
  'IN': 113,
  'GB': 242,
  'DE': 94,
  'FR': 84,
  'IT': 118,
  'ES': 217,
  'NL': 176,
  'RU': 203,
  'CA': 39,
  'AU': 12,
  'NZ': 183,
  'BR': 32,
  'MX': 166,
  'TR': 235,
  'CH': 223,
  'NO': 177,
  'SE': 221,
  'PL': 191,
  'IE': 68,
  'AE': 224,
  'ZA': 209,
};

String? resolveWindowsTimezone(String ianaTz, String countryCode) {
  final exact = ianaToWindowsTimezone[ianaTz.trim()];
  if (exact != null) return exact;
  return switch (countryCode.toUpperCase()) {
    'CN' || 'HK' || 'MO' => 'China Standard Time',
    'TW' => 'Taipei Standard Time',
    'JP' => 'Tokyo Standard Time',
    'KR' => 'Korea Standard Time',
    'SG' || 'MY' || 'PH' => 'Singapore Standard Time',
    'TH' || 'VN' || 'ID' => 'SE Asia Standard Time',
    'IN' => 'India Standard Time',
    'GB' || 'IE' => 'GMT Standard Time',
    'DE' || 'NL' || 'CH' || 'IT' || 'NO' || 'SE' => 'W. Europe Standard Time',
    'FR' || 'ES' => 'Romance Standard Time',
    'RU' => 'Russian Standard Time',
    'TR' => 'Turkey Standard Time',
    'AU' => 'AUS Eastern Standard Time',
    'NZ' => 'New Zealand Standard Time',
    'BR' => 'E. South America Standard Time',
    'MX' => 'Central Standard Time (Mexico)',
    'CA' => 'Eastern Standard Time',
    _ => 'Pacific Standard Time',
  };
}

String _bcp47ToPosix(String locale) => locale.replaceAll('-', '_');

const _tzRegKey = r'SYSTEM\CurrentControlSet\Control\TimeZoneInformation';
const _intlRegKey = r'Control Panel\International';
const _geoRegKey = r'Control Panel\International\Geo';
const _userProfileRegKey = r'Control Panel\International\User Profile';
const _envRegKey = r'Environment';

/// Safe, zero-cmd / zero-PowerShell OS environment synchronizer using native Win32 FFI.
class SystemEnvSynchronizer {
  const SystemEnvSynchronizer();

  File _backupFile(String homeDirPath) =>
      File(p.join(homeDirPath, 'veil_system_env_backup.json'));

  Future<bool> hasBackup(String homeDirPath) =>
      _backupFile(homeDirPath).exists();

  Future<SystemEnvSnapshot?> loadBackup(String homeDirPath) async {
    final f = _backupFile(homeDirPath);
    if (!await f.exists()) return null;
    try {
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is Map<String, dynamic>) {
        return SystemEnvSnapshot.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  /// Reads live Windows timezone, GeoID, Culture, Languages, and TZ/LANG purely via Win32 Registry FFI
  /// (0 ms, zero powershell.exe / cmd.exe / conhost windows!).
  Future<SystemEnvSnapshot> inspectHost() async {
    if (!Platform.isWindows) {
      return SystemEnvSnapshot(
        supported: false,
        windowsTimezone: DateTime.now().timeZoneName,
        culture: Platform.localeName,
        languages: [Platform.localeName],
        capturedAt: DateTime.now().toUtc().toIso8601String(),
      );
    }

    final winTz = Win32NativeEnv.readRegString(
      localMachine: true,
      subKey: _tzRegKey,
      valueName: 'TimeZoneKeyName',
    ) ?? DateTime.now().timeZoneName;

    final geoStr = Win32NativeEnv.readRegString(
      localMachine: false,
      subKey: _geoRegKey,
      valueName: 'Nation',
    );
    final geoId = int.tryParse(geoStr ?? '') ?? 0;

    final culture = Win32NativeEnv.readRegString(
      localMachine: false,
      subKey: _intlRegKey,
      valueName: 'LocaleName',
    ) ?? Platform.localeName;

    final langs = Win32NativeEnv.readRegMultiSz(
      localMachine: false,
      subKey: _userProfileRegKey,
      valueName: 'Languages',
    );

    final envTz = Win32NativeEnv.readRegString(
      localMachine: false,
      subKey: _envRegKey,
      valueName: 'TZ',
    ) ?? '';

    final envLang = Win32NativeEnv.readRegString(
      localMachine: false,
      subKey: _envRegKey,
      valueName: 'LANG',
    ) ?? '';

    return SystemEnvSnapshot(
      supported: true,
      windowsTimezone: winTz.trim(),
      geoId: geoId,
      culture: culture.trim(),
      languages: langs.isNotEmpty ? langs : [culture.trim()],
      envTz: envTz.trim(),
      envLang: envLang.trim(),
      capturedAt: DateTime.now().toUtc().toIso8601String(),
    );
  }

  /// Sets Windows timezone invisibly via CREATE_NO_WINDOW tzutil.exe.
  /// Only asks for UAC elevation when [allowElevationPrompt] is true (explicit user click).
  Future<bool> _setWindowsTimezone(
    String winTz, {
    required bool allowElevationPrompt,
  }) async {
    final safeTz = winTz.replaceAll('"', '').trim();
    if (safeTz.isEmpty) return false;

    final cur = Win32NativeEnv.readRegString(
      localMachine: true,
      subKey: _tzRegKey,
      valueName: 'TimeZoneKeyName',
    )?.trim();
    if (cur != null && cur.toLowerCase() == safeTz.toLowerCase()) {
      return true;
    }

    final sysRoot = Platform.environment['SystemRoot'] ?? r'C:\Windows';
    final tzutilPath = p.join(sysRoot, 'System32', 'tzutil.exe');
    final rc = Win32NativeEnv.runHiddenExecutable(
      '"$tzutilPath" /s "$safeTz"',
      timeoutMs: 4000,
    );
    if (rc == 0) return true;

    if (allowElevationPrompt) {
      final elevatedRc = await windows?.runas(
        tzutilPath,
        '/s "$safeTz"',
        showWindow: false,
        waitExit: const Duration(seconds: 8),
      );
      return elevatedRc == 0;
    }
    return false;
  }

  /// Aligns host Windows OS environment using 100% native Win32 FFI (zero cmd/PowerShell windows!).
  /// Set [interactive] = false for background auto-sync so it NEVER pops UAC or flushes active TUN DNS.
  Future<SystemEnvSyncResult> applyIdentityEnvironment({
    required String homeDirPath,
    required String countryCode,
    required String ianaTimezone,
    required String locale,
    bool interactive = true,
  }) async {
    if (!Platform.isWindows) {
      if (Platform.isAndroid && interactive) {
        final opened = await app?.openSystemSettings('date') ?? false;
        return SystemEnvSyncResult(
          success: opened,
          timezoneApplied: false,
          regionApplied: false,
          languageApplied: false,
          dnsFlushed: false,
          message: opened
              ? 'Opened Android Date & Time settings · Target: $ianaTimezone ($locale)'
              : 'Unable to open Android system settings.',
        );
      }
      return const SystemEnvSyncResult(
        success: false,
        timezoneApplied: false,
        regionApplied: false,
        languageApplied: false,
        dnsFlushed: false,
        message: 'Silent global OS sync is available on Windows desktop.',
      );
    }

    // 1. Capture pristine baseline snapshot once before modifying anything
    final backup = _backupFile(homeDirPath);
    if (!await backup.exists()) {
      final baseline = await inspectHost();
      await backup.parent.create(recursive: true);
      await backup.writeAsString(
        const JsonEncoder.withIndent('  ').convert(baseline.toJson()),
      );
    }

    final winTz = resolveWindowsTimezone(ianaTimezone, countryCode) ??
        'Pacific Standard Time';
    final geoId = countryToWindowsGeoId[countryCode.toUpperCase()] ?? 244;
    final cleanLocale = locale.replaceAll(RegExp(r'[^A-Za-z0-9\-]'), '');
    final safeLocale = cleanLocale.isNotEmpty ? cleanLocale : 'en-US';
    final posixLang = '${_bcp47ToPosix(safeLocale)}.UTF-8';
    final safeIana =
        ianaTimezone.replaceAll(RegExp(r'[^A-Za-z0-9/_\-\+]'), '');

    // 2. Timezone (hidden CreateProcessW CREATE_NO_WINDOW; UAC only on manual click)
    final tzOk = await _setWindowsTimezone(
      winTz,
      allowElevationPrompt: interactive,
    );

    // 3. Windows GeoID & Culture via native Win32 API (zero subprocess)
    final geoOk = Win32NativeEnv.setUserGeoId(geoId);
    final cultureOk = Win32NativeEnv.writeRegString(
      subKey: _intlRegKey,
      valueName: 'LocaleName',
      value: safeLocale,
    );
    final regOk = geoOk || cultureOk;

    // 4. Preferred Language ordering (strictly preserves user's existing IMEs/keyboards)
    final existingLangs = Win32NativeEnv.readRegMultiSz(
      localMachine: false,
      subKey: _userProfileRegKey,
      valueName: 'Languages',
    );
    final reordered = <String>[
      safeLocale,
      for (final tag in existingLangs)
        if (tag.toLowerCase() != safeLocale.toLowerCase()) tag,
    ];
    final langOk = Win32NativeEnv.writeRegMultiSz(
      subKey: _userProfileRegKey,
      valueName: 'Languages',
      values: reordered,
    );

    // 5. User TZ & LANG env vars via native registry + non-blocking Environment broadcast
    if (safeIana.isNotEmpty) {
      Win32NativeEnv.writeRegString(
        subKey: _envRegKey,
        valueName: 'TZ',
        value: safeIana,
      );
    }
    Win32NativeEnv.writeRegString(
      subKey: _envRegKey,
      valueName: 'LANG',
      value: posixLang,
    );
    Win32NativeEnv.broadcastSettingChange('Environment');

    // 6. Flush DNS resolver cache natively ONLY on manual click (never interrupt live TUN auto-sync)
    final dnsOk = interactive ? Win32NativeEnv.flushDnsCache() : false;

    final live = await inspectHost();
    final ok = tzOk || regOk || langOk;
    final parts = <String>[
      if (tzOk) 'TZ=$winTz',
      if (regOk) 'GeoID=$geoId/$safeLocale',
      if (langOk) 'Lang=$safeLocale',
      if (dnsOk) 'DNS Flushed',
    ];
    return SystemEnvSyncResult(
      success: ok,
      timezoneApplied: tzOk,
      regionApplied: regOk,
      languageApplied: langOk,
      dnsFlushed: dnsOk,
      message: parts.isNotEmpty ? parts.join(' · ') : 'No OS fields changed',
      current: live,
    );
  }

  /// Restores the exact pre-sync Windows Timezone, GeoID, Culture, Language List, and env vars
  /// purely via native Win32 FFI (zero cmd/PowerShell windows).
  Future<SystemEnvSyncResult> restoreOriginalEnvironment(
    String homeDirPath,
  ) async {
    if (!Platform.isWindows) {
      return const SystemEnvSyncResult(
        success: false,
        timezoneApplied: false,
        regionApplied: false,
        languageApplied: false,
        dnsFlushed: false,
        message: 'Not supported on this platform',
      );
    }

    final saved = await loadBackup(homeDirPath);
    if (saved == null) {
      return const SystemEnvSyncResult(
        success: false,
        timezoneApplied: false,
        regionApplied: false,
        languageApplied: false,
        dnsFlushed: false,
        message: 'No backup snapshot found',
      );
    }

    final tzOk = saved.windowsTimezone.isNotEmpty
        ? await _setWindowsTimezone(
            saved.windowsTimezone,
            allowElevationPrompt: true,
          )
        : false;

    var regOk = false;
    if (saved.geoId > 0) {
      regOk = Win32NativeEnv.setUserGeoId(saved.geoId) || regOk;
    }
    if (saved.culture.isNotEmpty) {
      regOk =
          Win32NativeEnv.writeRegString(
            subKey: _intlRegKey,
            valueName: 'LocaleName',
            value: saved.culture,
          ) ||
          regOk;
    }

    final langOk = saved.languages.isNotEmpty
        ? Win32NativeEnv.writeRegMultiSz(
            subKey: _userProfileRegKey,
            valueName: 'Languages',
            values: saved.languages,
          )
        : false;

    if (saved.envTz.isEmpty) {
      Win32NativeEnv.deleteRegValue(subKey: _envRegKey, valueName: 'TZ');
    } else {
      Win32NativeEnv.writeRegString(
        subKey: _envRegKey,
        valueName: 'TZ',
        value: saved.envTz,
      );
    }
    if (saved.envLang.isEmpty) {
      Win32NativeEnv.deleteRegValue(subKey: _envRegKey, valueName: 'LANG');
    } else {
      Win32NativeEnv.writeRegString(
        subKey: _envRegKey,
        valueName: 'LANG',
        value: saved.envLang,
      );
    }
    Win32NativeEnv.broadcastSettingChange('Environment');
    final dnsOk = Win32NativeEnv.flushDnsCache();

    if (tzOk || regOk || langOk) {
      await _backupFile(homeDirPath)
          .delete()
          .catchError((_) => _backupFile(homeDirPath));
    }

    final live = await inspectHost();
    return SystemEnvSyncResult(
      success: tzOk || regOk || langOk,
      timezoneApplied: tzOk,
      regionApplied: regOk,
      languageApplied: langOk,
      dnsFlushed: dnsOk,
      message: 'Restored ${live.windowsTimezone} / ${live.culture}',
      current: live,
    );
  }
}
