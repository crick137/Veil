import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import 'identity_l10n.dart';
import 'real_identity_engine.dart';
import 'system_env_sync.dart';

class IdentityAccount {
  IdentityAccount({
    required this.id,
    required this.serviceName,
    required this.loginUrl,
    required this.email,
    required this.username,
    required this.password,
    required this.status,
    required this.updatedAt,
  });

  final String id;
  final String serviceName;
  final String loginUrl;
  final String email;
  final String username;
  final String password;
  final String status; // 'pending' | 'active'
  final String updatedAt;

  IdentityAccount copyWith({
    String? serviceName,
    String? loginUrl,
    String? email,
    String? username,
    String? password,
    String? status,
    String? updatedAt,
  }) => IdentityAccount(
    id: id,
    serviceName: serviceName ?? this.serviceName,
    loginUrl: loginUrl ?? this.loginUrl,
    email: email ?? this.email,
    username: username ?? this.username,
    password: password ?? this.password,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'serviceName': serviceName,
    'loginUrl': loginUrl,
    'email': email,
    'username': username,
    'password': password,
    'status': status,
    'updatedAt': updatedAt,
  };

  factory IdentityAccount.fromJson(Map<String, dynamic> m) => IdentityAccount(
    id: (m['id'] ?? '').toString(),
    serviceName: (m['serviceName'] ?? '').toString(),
    loginUrl: (m['loginUrl'] ?? '').toString(),
    email: (m['email'] ?? '').toString(),
    username: (m['username'] ?? '').toString(),
    password: (m['password'] ?? '').toString(),
    status: (m['status'] ?? 'pending').toString(),
    updatedAt: (m['updatedAt'] ?? '').toString(),
  );
}

class IdentityRecord {
  IdentityRecord({
    required this.id,
    required this.matchKey,
    required this.countryCode,
    required this.city,
    this.district = '',
    this.state = '',
    required this.timezone,
    required this.locale,
    required this.exitIp,
    required this.isp,
    required this.purity,
    required this.latitude,
    required this.longitude,
    required this.fullName,
    this.nativeName = '',
    this.latinName = '',
    this.gender = 'Male',
    this.occupation = '',
    this.nationalId = '',
    this.addressSource = 'registry',
    required this.username,
    required this.email,
    required this.emailSource,
    required this.password,
    required this.phone,
    required this.dob,
    required this.street,
    required this.postalCode,
    required this.updatedAt,
    required this.accounts,
  });

  final String id;
  final String matchKey;
  final String countryCode;
  final String city;
  final String district;
  final String state;
  final String timezone;
  final String locale;
  final String exitIp;
  final String isp;
  final String purity;
  final double latitude;
  final double longitude;
  final String fullName;
  final String nativeName;
  final String latinName;
  final String gender;
  final String occupation;
  final String nationalId;
  final String addressSource; // 'osm' | 'registry'
  final String username;
  final String email;
  final String emailSource;
  final String password;
  final String phone;
  final String dob;
  final String street;
  final String postalCode;
  final String updatedAt;
  final List<IdentityAccount> accounts;

  String displayNameForLang(String uiLang) {
    final nat = nativeName.trim();
    final lat = latinName.trim();
    if (nat.isEmpty || lat.isEmpty || nat == lat) {
      return fullName;
    }
    if (uiLang == 'en' || uiLang == 'fr' || uiLang == 'es' || uiLang == 'ru') {
      return '$lat ($nat)';
    }
    return '$nat ($lat)';
  }

  String get formattedAddress {
    final parts = <String>[
      if (street.isNotEmpty) street,
      if (district.isNotEmpty && !street.contains(district) && district != city)
        district,
      if (city.isNotEmpty && !street.contains(city)) city,
      if (state.isNotEmpty && state != city && !street.contains(state)) state,
      if (postalCode.isNotEmpty) postalCode,
    ];
    return parts.join(', ');
  }

  String get openStreetMapUrl =>
      'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=17/$latitude/$longitude';

  IdentityRecord copyWith({
    String? exitIp,
    String? isp,
    String? purity,
    String? fullName,
    String? nativeName,
    String? latinName,
    String? gender,
    String? occupation,
    String? nationalId,
    String? addressSource,
    String? district,
    String? state,
    String? username,
    String? email,
    String? emailSource,
    String? phone,
    String? dob,
    String? street,
    String? postalCode,
    String? updatedAt,
    List<IdentityAccount>? accounts,
  }) => IdentityRecord(
    id: id,
    matchKey: matchKey,
    countryCode: countryCode,
    city: city,
    district: district ?? this.district,
    state: state ?? this.state,
    timezone: timezone,
    locale: locale,
    exitIp: exitIp ?? this.exitIp,
    isp: isp ?? this.isp,
    purity: purity ?? this.purity,
    latitude: latitude,
    longitude: longitude,
    fullName: fullName ?? this.fullName,
    nativeName: nativeName ?? this.nativeName,
    latinName: latinName ?? this.latinName,
    gender: gender ?? this.gender,
    occupation: occupation ?? this.occupation,
    nationalId: nationalId ?? this.nationalId,
    addressSource: addressSource ?? this.addressSource,
    username: username ?? this.username,
    email: email ?? this.email,
    emailSource: emailSource ?? this.emailSource,
    password: password,
    phone: phone ?? this.phone,
    dob: dob ?? this.dob,
    street: street ?? this.street,
    postalCode: postalCode ?? this.postalCode,
    updatedAt: updatedAt ?? this.updatedAt,
    accounts: accounts ?? this.accounts,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'matchKey': matchKey,
    'countryCode': countryCode,
    'city': city,
    'district': district,
    'state': state,
    'timezone': timezone,
    'locale': locale,
    'exitIp': exitIp,
    'isp': isp,
    'purity': purity,
    'latitude': latitude,
    'longitude': longitude,
    'fullName': fullName,
    'nativeName': nativeName,
    'latinName': latinName,
    'gender': gender,
    'occupation': occupation,
    'nationalId': nationalId,
    'addressSource': addressSource,
    'username': username,
    'email': email,
    'emailSource': emailSource,
    'password': password,
    'phone': phone,
    'dob': dob,
    'street': street,
    'postalCode': postalCode,
    'updatedAt': updatedAt,
    'accounts': [for (final a in accounts) a.toJson()],
  };

  factory IdentityRecord.fromJson(Map<String, dynamic> m) => IdentityRecord(
    id: (m['id'] ?? '').toString(),
    matchKey: (m['matchKey'] ?? '').toString(),
    countryCode: (m['countryCode'] ?? 'US').toString(),
    city: (m['city'] ?? 'Unknown').toString(),
    district: (m['district'] ?? '').toString(),
    state: (m['state'] ?? '').toString(),
    timezone: (m['timezone'] ?? 'UTC').toString(),
    locale: (m['locale'] ?? 'en-US').toString(),
    exitIp: (m['exitIp'] ?? '').toString(),
    isp: (m['isp'] ?? '').toString(),
    purity: (m['purity'] ?? 'RESIDENTIAL').toString(),
    latitude: (m['latitude'] is num) ? (m['latitude'] as num).toDouble() : 0.0,
    longitude: (m['longitude'] is num)
        ? (m['longitude'] as num).toDouble()
        : 0.0,
    fullName: (m['fullName'] ?? '').toString(),
    nativeName: (m['nativeName'] ?? '').toString(),
    latinName: (m['latinName'] ?? '').toString(),
    gender: (m['gender'] ?? 'Male').toString(),
    occupation: (m['occupation'] ?? '').toString(),
    nationalId: (m['nationalId'] ?? '').toString(),
    addressSource: (m['addressSource'] ?? 'registry').toString(),
    username: (m['username'] ?? '').toString(),
    email: (m['email'] ?? '').toString(),
    emailSource: (m['emailSource'] ?? '').toString(),
    password: (m['password'] ?? '').toString(),
    phone: (m['phone'] ?? '').toString(),
    dob: (m['dob'] ?? '').toString(),
    street: (m['street'] ?? '').toString(),
    postalCode: (m['postalCode'] ?? '').toString(),
    updatedAt: (m['updatedAt'] ?? '').toString(),
    accounts: [
      for (final item in (m['accounts'] as List? ?? const []))
        if (item is Map<String, dynamic>) IdentityAccount.fromJson(item),
    ],
  );
}

class TempMailbox {
  TempMailbox({
    required this.email,
    required this.provider,
    required this.providerLabel,
    this.token = '',
    this.mailbox = '',
    this.sidToken = '',
    required this.createdAt,
  });

  final String email;
  final String provider;
  final String providerLabel;
  final String token;
  final String mailbox;
  final String sidToken;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'email': email,
    'provider': provider,
    'providerLabel': providerLabel,
    'token': token,
    'mailbox': mailbox,
    'sidToken': sidToken,
    'createdAt': createdAt,
  };

  factory TempMailbox.fromJson(Map<String, dynamic> m) => TempMailbox(
    email: (m['email'] ?? '').toString(),
    provider: (m['provider'] ?? '').toString(),
    providerLabel: (m['providerLabel'] ?? '').toString(),
    token: (m['token'] ?? '').toString(),
    mailbox: (m['mailbox'] ?? '').toString(),
    sidToken: (m['sidToken'] ?? '').toString(),
    createdAt: (m['createdAt'] ?? '').toString(),
  );
}

class TempMailMessage {
  TempMailMessage({
    required this.id,
    required this.from,
    required this.subject,
    required this.snippet,
    required this.otpCodes,
    required this.verifyLinks,
  });

  final String id;
  final String from;
  final String subject;
  final String snippet;
  final List<String> otpCodes;
  final List<String> verifyLinks;
}

class IdentityHubState {
  const IdentityHubState({
    this.loaded = false,
    this.busy = false,
    this.browserBusy = false,
    this.mailBusy = false,
    this.sysEnvBusy = false,
    this.emailDomain = '',
    this.autoSyncOnExitChange = true,
    this.autoSyncSystemEnv = false,
    this.activeId,
    this.records = const [],
    this.currentTempMail,
    this.tempMailHistory = const [],
    this.tempMessages = const [],
    this.systemEnv,
    this.systemEnvBackedUp = false,
    this.statusMessage = '',
  });

  final bool loaded;
  final bool busy;
  final bool browserBusy;
  final bool mailBusy;
  final bool sysEnvBusy;
  final String emailDomain;
  final bool autoSyncOnExitChange;
  final bool autoSyncSystemEnv;
  final String? activeId;
  final List<IdentityRecord> records;
  final TempMailbox? currentTempMail;
  final List<TempMailbox> tempMailHistory;
  final List<TempMailMessage> tempMessages;
  final SystemEnvSnapshot? systemEnv;
  final bool systemEnvBackedUp;
  final String statusMessage;

  IdentityRecord? get activeRecord {
    if (records.isEmpty) return null;
    if (activeId == null) return records.first;
    for (final r in records) {
      if (r.id == activeId) return r;
    }
    return records.first;
  }

  IdentityHubState copyWith({
    bool? loaded,
    bool? busy,
    bool? browserBusy,
    bool? mailBusy,
    bool? sysEnvBusy,
    String? emailDomain,
    bool? autoSyncOnExitChange,
    bool? autoSyncSystemEnv,
    String? activeId,
    List<IdentityRecord>? records,
    TempMailbox? currentTempMail,
    bool clearCurrentTempMail = false,
    List<TempMailbox>? tempMailHistory,
    List<TempMailMessage>? tempMessages,
    SystemEnvSnapshot? systemEnv,
    bool? systemEnvBackedUp,
    String? statusMessage,
  }) => IdentityHubState(
    loaded: loaded ?? this.loaded,
    busy: busy ?? this.busy,
    browserBusy: browserBusy ?? this.browserBusy,
    mailBusy: mailBusy ?? this.mailBusy,
    sysEnvBusy: sysEnvBusy ?? this.sysEnvBusy,
    emailDomain: emailDomain ?? this.emailDomain,
    autoSyncOnExitChange: autoSyncOnExitChange ?? this.autoSyncOnExitChange,
    autoSyncSystemEnv: autoSyncSystemEnv ?? this.autoSyncSystemEnv,
    activeId: activeId ?? this.activeId,
    records: records ?? this.records,
    currentTempMail: clearCurrentTempMail
        ? null
        : (currentTempMail ?? this.currentTempMail),
    tempMailHistory: tempMailHistory ?? this.tempMailHistory,
    tempMessages: tempMessages ?? this.tempMessages,
    systemEnv: systemEnv ?? this.systemEnv,
    systemEnvBackedUp: systemEnvBackedUp ?? this.systemEnvBackedUp,
    statusMessage: statusMessage ?? this.statusMessage,
  );
}

String generateStrongPassword([int length = 18]) {
  const up = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  const lo = 'abcdefghijkmnopqrstuvwxyz';
  const dg = '23456789';
  const sy = '!@#\$%^&*_-+=';
  const all = '$up$lo$dg$sy';
  final rng = Random.secure();
  final chars = <String>[
    up[rng.nextInt(up.length)],
    up[rng.nextInt(up.length)],
    lo[rng.nextInt(lo.length)],
    lo[rng.nextInt(lo.length)],
    dg[rng.nextInt(dg.length)],
    dg[rng.nextInt(dg.length)],
    sy[rng.nextInt(sy.length)],
    sy[rng.nextInt(sy.length)],
  ];
  while (chars.length < length) {
    chars.add(all[rng.nextInt(all.length)]);
  }
  chars.shuffle(rng);
  return chars.join();
}

String randomHex(int chars) {
  final rng = Random.secure();
  final sb = StringBuffer();
  for (var i = 0; i < chars; i++) {
    sb.write(rng.nextInt(16).toRadixString(16));
  }
  return sb.toString();
}

List<String> extractOtpCodes(String text) {
  final found = <String>[];
  final seen = <String>{};
  final patterns = [
    RegExp(
      r'(?:code|otp|pin|verify|verification|passcode|token|验证码|校验码|动态码)[^\d]{0,24}(\d{4,8})\b',
      caseSensitive: false,
    ),
    RegExp(r'\b(\d{3}-\d{3})\b'),
    RegExp(r'\b(\d{6})\b'),
  ];
  for (final rx in patterns) {
    for (final m in rx.allMatches(text)) {
      final code = m.group(1) ?? '';
      if (RegExp(r'^(19|20)\d{2}$').hasMatch(code)) continue;
      if (code.isNotEmpty && seen.add(code)) {
        found.add(code);
        if (found.length >= 4) return found;
      }
    }
  }
  return found;
}

List<String> extractVerifyLinks(String text) {
  final out = <String>[];
  final seen = <String>{};
  final urlRx = RegExp(r'''https?://[^\s"'<>)\]]+''', caseSensitive: false);
  final hintRx = RegExp(
    r'(verify|confirm|activate|auth|magic|token|login|validate|email)',
    caseSensitive: false,
  );
  for (final m in urlRx.allMatches(text)) {
    final cleaned = (m.group(0) ?? '').replaceAll(RegExp(r'[.,;:]+$'), '');
    if (cleaned.isNotEmpty && hintRx.hasMatch(cleaned) && seen.add(cleaned)) {
      out.add(cleaned);
      if (out.length >= 3) break;
    }
  }
  return out;
}

String _stripHtml(String html) {
  return html
      .replaceAll(
        RegExp(
          r'<(script|style)[^>]*>.*?</\1>',
          caseSensitive: false,
          dotAll: true,
        ),
        ' ',
      )
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

bool _isLegacyBrokenRecord(IdentityRecord r) {
  final cc = r.countryCode.toUpperCase();
  // Detect old US-fallback corruption (e.g. CN IP assigned en-US / +1 phone)
  if (cc != 'US' && cc != 'CA' && r.phone.startsWith('+1 ')) {
    return true;
  }
  if (cc == 'CN' && r.locale == 'en-US') {
    return true;
  }
  return false;
}

final identityHubProvider =
    NotifierProvider<IdentityHubNotifier, IdentityHubState>(
      IdentityHubNotifier.new,
    );

class IdentityHubNotifier extends Notifier<IdentityHubState> {
  static const _sysSync = SystemEnvSynchronizer();
  String _lastSyncedIp = '';
  String _lastSyncedSysKey = '';
  Timer? _exitSyncDebounce;
  bool _storageLoaded = false;

  IdentityStrings get _s =>
      IdentityStrings.fromCode(currentAppLocalizations.localeName);

  bool get _isZh => _s.lang == 'zh';

  @override
  IdentityHubState build() {
    ref.onDispose(() {
      _exitSyncDebounce?.cancel();
      _exitSyncDebounce = null;
    });
    ref.listen(
      outboundIpProbeProvider.select((s) => s.entryOf(routedOutbound).value),
      (prev, next) {
        if (next != null &&
            next.ip.isNotEmpty &&
            next.ip != _lastSyncedIp &&
            state.autoSyncOnExitChange) {
          _exitSyncDebounce?.cancel();
          _exitSyncDebounce = Timer(const Duration(milliseconds: 2200), () {
            unawaited(syncForCurrentExit(ipHint: next));
          });
        }
      },
    );
    if (!_storageLoaded) {
      _storageLoaded = true;
      unawaited(_loadFromDisk());
      unawaited(inspectSystemEnvironment());
    }
    return const IdentityHubState();
  }

  Future<File> _stateFile() async {
    final home = await appPath.homeDirPath;
    final veilFile = File(p.join(home, 'veil_identity_hub.json'));
    if (await veilFile.exists()) return veilFile;
    final legacyFile = File(p.join(home, 'apex_identity_hub.json'));
    if (await legacyFile.exists()) {
      await legacyFile.copy(veilFile.path).catchError((_) => veilFile);
      return veilFile;
    }
    return veilFile;
  }

  Future<void> _loadFromDisk() async {
    try {
      final f = await _stateFile();
      if (await f.exists()) {
        final raw = jsonDecode(await f.readAsString());
        if (raw is Map<String, dynamic>) {
          final recs = <IdentityRecord>[
            for (final it in (raw['records'] as List? ?? const []))
              if (it is Map<String, dynamic>) IdentityRecord.fromJson(it),
          ];
          final hist = <TempMailbox>[
            for (final it in (raw['tempMailHistory'] as List? ?? const []))
              if (it is Map<String, dynamic>) TempMailbox.fromJson(it),
          ];
          final curTm = raw['currentTempMail'] is Map<String, dynamic>
              ? TempMailbox.fromJson(
                  raw['currentTempMail'] as Map<String, dynamic>,
                )
              : null;
          final rawDomain = (raw['emailDomain'] ?? '').toString().trim();
          final domainConfigured = raw['domainConfigured'] == true;
          final effectiveDomain = domainConfigured ? rawDomain : '';

          // Filter out legacy broken US-fallback records (e.g. CN +1 212)
          final cleanedRecs = [
            for (final r in recs)
              if (!_isLegacyBrokenRecord(r)) r,
          ];
          final hadCorrupted = cleanedRecs.length != recs.length;

          state = state.copyWith(
            loaded: true,
            emailDomain: effectiveDomain,
            autoSyncOnExitChange: raw['autoSyncOnExitChange'] != false,
            autoSyncSystemEnv: raw['autoSyncSystemEnv'] == true,
            activeId: cleanedRecs.any((r) => r.id == raw['activeId']?.toString())
                ? raw['activeId']?.toString()
                : (cleanedRecs.isNotEmpty ? cleanedRecs.first.id : null),
            records: cleanedRecs,
            currentTempMail: curTm,
            tempMailHistory: hist,
          );
          if (effectiveDomain != rawDomain || hadCorrupted) {
            unawaited(_saveToDisk());
          }
          final ipNow = ref
              .read(outboundIpProbeProvider)
              .entryOf(routedOutbound)
              .value;
          if ((cleanedRecs.isEmpty || hadCorrupted) &&
              ipNow != null &&
              ipNow.ip.isNotEmpty) {
            unawaited(syncForCurrentExit(ipHint: ipNow, forceNew: hadCorrupted));
          }
          return;
        }
      }
    } catch (_) {}
    state = state.copyWith(loaded: true);
    final ipNow = ref
        .read(outboundIpProbeProvider)
        .entryOf(routedOutbound)
        .value;
    if (ipNow != null && ipNow.ip.isNotEmpty) {
      unawaited(syncForCurrentExit(ipHint: ipNow));
    }
  }

  Future<void> _saveToDisk() async {
    try {
      final f = await _stateFile();
      await f.parent.create(recursive: true);
      final data = {
        'emailDomain': state.emailDomain,
        'domainConfigured': state.emailDomain.isNotEmpty,
        'autoSyncOnExitChange': state.autoSyncOnExitChange,
        'autoSyncSystemEnv': state.autoSyncSystemEnv,
        'activeId': state.activeId,
        'records': [for (final r in state.records) r.toJson()],
        'currentTempMail': state.currentTempMail?.toJson(),
        'tempMailHistory': [for (final h in state.tempMailHistory) h.toJson()],
      };
      await f.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    } catch (_) {}
  }

  int get _activeMixedPort => ref.read(patchClashConfigProvider).mixedPort;

  Dio _buildDio({bool useProxy = true, Duration? timeout}) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: timeout ?? const Duration(seconds: 8),
        receiveTimeout: timeout ?? const Duration(seconds: 10),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      ),
    );
    final port = _activeMixedPort;
    final credential = ref.read(hostCredentialProvider);
    final userInfo = credential.isNotEmpty ? '$credential@' : '';
    final isCoreRunning = ref.read(isStartProvider);
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.connectionTimeout = timeout ?? const Duration(seconds: 8);
        if (useProxy && isCoreRunning && port > 0) {
          client.findProxy = (_) => 'PROXY ${userInfo}127.0.0.1:$port; DIRECT';
        } else {
          client.findProxy = (_) => 'DIRECT';
        }
        return client;
      },
    );
    return dio;
  }

  Future<Map<String, dynamic>?> _probeExitDetails() async {
    final dio = _buildDio(useProxy: true, timeout: const Duration(seconds: 6));
    try {
      final r = await dio.get<dynamic>(
        'http://ip-api.com/json/?fields=status,country,countryCode,regionName,city,zip,lat,lon,timezone,isp,org,proxy,hosting,query',
      );
      if (r.statusCode == 200 && r.data is Map) {
        final d = Map<String, dynamic>.from(r.data as Map);
        if (d['status'] == 'success') {
          final isProxy = d['proxy'] == true;
          final isHosting = d['hosting'] == true;
          return {
            'ip': (d['query'] ?? '').toString(),
            'countryCode': (d['countryCode'] ?? 'US').toString().toUpperCase(),
            'state': (d['regionName'] ?? '').toString(),
            'city': (d['city'] ?? 'Unknown').toString(),
            'postal': (d['zip'] ?? '').toString(),
            'lat': (d['lat'] is num) ? (d['lat'] as num).toDouble() : 0.0,
            'lon': (d['lon'] is num) ? (d['lon'] as num).toDouble() : 0.0,
            'timezone': (d['timezone'] ?? 'UTC').toString(),
            'isp': (d['isp'] ?? d['org'] ?? '').toString(),
            'purity': isProxy
                ? 'PROXY_FLAGGED'
                : (isHosting ? 'DATACENTER' : 'RESIDENTIAL'),
          };
        }
      }
    } catch (_) {}
    try {
      final r = await dio.get<dynamic>('https://ipwho.is/');
      if (r.statusCode == 200 && r.data is Map) {
        final d = Map<String, dynamic>.from(r.data as Map);
        if (d['success'] == true) {
          final tz = d['timezone'] is Map
              ? (d['timezone']['id'] ?? 'UTC').toString()
              : 'UTC';
          final isp = d['connection'] is Map
              ? (d['connection']['isp'] ?? '').toString()
              : '';
          return {
            'ip': (d['ip'] ?? '').toString(),
            'countryCode': (d['country_code'] ?? 'US').toString().toUpperCase(),
            'state': (d['region'] ?? '').toString(),
            'city': (d['city'] ?? 'Unknown').toString(),
            'postal': (d['postal'] ?? '').toString(),
            'lat': (d['latitude'] is num)
                ? (d['latitude'] as num).toDouble()
                : 0.0,
            'lon': (d['longitude'] is num)
                ? (d['longitude'] as num).toDouble()
                : 0.0,
            'timezone': tz,
            'isp': isp,
            'purity': 'RESIDENTIAL',
          };
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> syncForCurrentExit({
    bool forceNew = false,
    IpInfo? ipHint,
  }) async {
    if (state.busy) return;
    state = state.copyWith(
      busy: true,
      statusMessage: _isZh
          ? '正在探测出口并匹配 OpenStreetMap 实景门牌...'
          : 'Probing exit IP & resolving real OpenStreetMap premise...',
    );
    try {
      final geo = await _probeExitDetails();
      final cc = (geo?['countryCode'] as String?) ??
          (ipHint?.countryCode.toUpperCase() ?? 'US');
      final ip = (geo?['ip'] as String?) ?? (ipHint?.ip ?? '127.0.0.1');
      final city = (geo?['city'] as String?) ?? cc;
      final regionState = (geo?['state'] as String?) ?? '';
      final tz = (geo?['timezone'] as String?) ?? '';
      final isp = (geo?['isp'] as String?) ?? '';
      final purity = (geo?['purity'] as String?) ?? 'RESIDENTIAL';
      final lat = (geo?['lat'] as double?) ?? 0.0;
      final lon = (geo?['lon'] as double?) ?? 0.0;
      final postal = (geo?['postal'] as String?) ?? '';
      _lastSyncedIp = ip;

      final cityKey = city.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      final matchKey = forceNew
          ? 'fresh:$cc:$ip:${DateTime.now().millisecondsSinceEpoch}'
          : 'region:$cc:${cityKey.isEmpty ? 'area' : cityKey}:$tz';

      final existingIdx = forceNew
          ? -1
          : state.records.indexWhere(
              (r) => r.matchKey == matchKey && !_isLegacyBrokenRecord(r),
            );
      final nowIso = DateTime.now().toUtc().toIso8601String();

      if (existingIdx >= 0) {
        final existing = state.records[existingIdx].copyWith(
          exitIp: ip,
          isp: isp.isNotEmpty ? isp : null,
          purity: purity,
          updatedAt: nowIso,
        );
        final updated = [...state.records];
        updated[existingIdx] = existing;
        state = state.copyWith(
          busy: false,
          activeId: existing.id,
          records: updated,
          statusMessage: _isZh
              ? '已复用同城身份: ${existing.fullName} ($cc/${existing.city})'
              : 'Reused local persona: ${existing.fullName} ($cc/${existing.city})',
        );
        await _saveToDisk();
        if (state.autoSyncSystemEnv && Platform.isWindows) {
          unawaited(syncSystemEnvironment(interactive: false));
        }
        return;
      }

      final seedStr =
          '$matchKey:${DateTime.now().microsecondsSinceEpoch}:${randomHex(6)}';
      final hash = sha256.convert(utf8.encode(seedStr)).toString();
      final seedInt = int.parse(hash.substring(0, 8), radix: 16);
      final rng = Random(seedInt);

      final dio = _buildDio(useProxy: true, timeout: const Duration(seconds: 6));
      final persona = await synthesizeRealisticPersona(
        countryCode: cc,
        detectedCity: city,
        detectedState: regionState,
        detectedPostal: postal,
        detectedTimezone: tz,
        detectedLat: lat,
        detectedLon: lon,
        rng: rng,
        dio: dio,
        allowLiveOsm: true,
      );

      final domain = state.emailDomain.trim().replaceFirst(RegExp(r'^@'), '');
      final curTm = state.currentTempMail;
      final String email;
      final String emailSource;
      if (domain.isNotEmpty) {
        email = '${persona.username}@$domain';
        emailSource = _isZh ? '自定义域名' : 'Custom Domain';
      } else if (curTm != null && curTm.email.isNotEmpty) {
        email = curTm.email;
        emailSource = curTm.providerLabel;
      } else {
        email = '';
        emailSource = '';
      }

      final rec = IdentityRecord(
        id: '${persona.countryCode.toLowerCase()}_${hash.substring(0, 10)}',
        matchKey: matchKey,
        countryCode: persona.countryCode,
        city: persona.address.city,
        district: persona.address.district,
        state: persona.address.state,
        timezone: persona.timezone,
        locale: persona.locale,
        exitIp: ip,
        isp: isp,
        purity: purity,
        latitude: persona.address.lat,
        longitude: persona.address.lon,
        fullName: persona.fullName,
        nativeName: persona.nativeName,
        latinName: persona.latinName,
        gender: persona.gender,
        occupation: persona.occupation,
        nationalId: persona.nationalId,
        addressSource: persona.address.source,
        username: persona.username,
        email: email,
        emailSource: emailSource,
        password: generateStrongPassword(18),
        phone: persona.phone,
        dob: persona.dob,
        street: persona.address.street,
        postalCode: persona.address.postalCode,
        updatedAt: nowIso,
        accounts: const [],
      );

      final nextList = [rec, ...state.records].take(40).toList();
      final srcTag = rec.addressSource == 'osm'
          ? (_isZh ? 'OSM 实景门牌' : 'OSM Premise')
          : (_isZh ? '实景地址库' : 'Verified Registry');
      state = state.copyWith(
        busy: false,
        activeId: rec.id,
        records: nextList,
        statusMessage: _isZh
            ? '已建立真实对齐身份: ${rec.fullName} ($srcTag · ${rec.countryCode}/${rec.city})'
            : 'Synthesized persona: ${rec.fullName} ($srcTag · ${rec.countryCode}/${rec.city})',
      );
      await _saveToDisk();
      if (state.autoSyncSystemEnv && Platform.isWindows) {
        unawaited(syncSystemEnvironment(interactive: false));
      }
    } catch (e) {
      state = state.copyWith(
        busy: false,
        statusMessage: _isZh ? '出口探测失败: $e' : 'Exit probe failed: $e',
      );
    }
  }

  // ---- One-Click System-Wide OS Environment Sync & Restore ----

  Future<void> inspectSystemEnvironment() async {
    try {
      final home = await appPath.homeDirPath;
      final snap = await _sysSync.inspectHost();
      final backedUp = await _sysSync.hasBackup(home);
      state = state.copyWith(
        systemEnv: snap,
        systemEnvBackedUp: backedUp,
      );
    } catch (_) {}
  }

  Future<SystemEnvSyncResult> syncSystemEnvironment({
    bool interactive = true,
  }) async {
    final active = state.activeRecord;
    if (active == null) {
      return SystemEnvSyncResult(
        success: false,
        timezoneApplied: false,
        regionApplied: false,
        languageApplied: false,
        dnsFlushed: false,
        message: _isZh ? '请先对齐身份' : 'Sync an identity first',
      );
    }
    final sysKey = '${active.countryCode}|${active.timezone}|${active.locale}';
    if (!interactive && sysKey == _lastSyncedSysKey) {
      return SystemEnvSyncResult(
        success: true,
        timezoneApplied: true,
        regionApplied: true,
        languageApplied: true,
        dnsFlushed: false,
        message: 'Already aligned ($sysKey)',
        current: state.systemEnv,
      );
    }
    if (state.sysEnvBusy) {
      return SystemEnvSyncResult(
        success: false,
        timezoneApplied: false,
        regionApplied: false,
        languageApplied: false,
        dnsFlushed: false,
        message: _isZh ? '系统环境同步进行中' : 'System sync already in progress',
        current: state.systemEnv,
      );
    }
    state = state.copyWith(
      sysEnvBusy: true,
      statusMessage: _isZh
          ? '正在静默同步系统时区 (${active.timezone})、地区与语言 (${active.locale})...'
          : 'Silently syncing OS timezone (${active.timezone}), region & locale (${active.locale})...',
    );
    final home = await appPath.homeDirPath;
    final res = await _sysSync.applyIdentityEnvironment(
      homeDirPath: home,
      countryCode: active.countryCode,
      ianaTimezone: active.timezone,
      locale: active.locale,
      interactive: interactive,
    );
    if (res.success) {
      _lastSyncedSysKey = sysKey;
    }
    final backedUp = await _sysSync.hasBackup(home);
    state = state.copyWith(
      sysEnvBusy: false,
      systemEnv: res.current ?? state.systemEnv,
      systemEnvBackedUp: backedUp,
      statusMessage: res.success
          ? (_isZh ? '系统环境已同步: ${res.message}' : 'System aligned: ${res.message}')
          : (_isZh ? '系统环境同步提示: ${res.message}' : 'System sync note: ${res.message}'),
    );
    return res;
  }

  Future<SystemEnvSyncResult> restoreSystemEnvironment() async {
    state = state.copyWith(
      sysEnvBusy: true,
      statusMessage: _isZh ? '正在还原原始系统环境...' : 'Restoring original OS environment...',
    );
    final home = await appPath.homeDirPath;
    final res = await _sysSync.restoreOriginalEnvironment(home);
    final backedUp = await _sysSync.hasBackup(home);
    state = state.copyWith(
      sysEnvBusy: false,
      systemEnv: res.current ?? state.systemEnv,
      systemEnvBackedUp: backedUp,
      statusMessage: res.success
          ? (_isZh ? '已还原原始系统环境: ${res.message}' : 'Restored host defaults: ${res.message}')
          : (_isZh ? '还原失败: ${res.message}' : 'Restore failed: ${res.message}'),
    );
    return res;
  }

  Future<void> setAutoSyncSystemEnv(bool enabled) async {
    state = state.copyWith(autoSyncSystemEnv: enabled);
    await _saveToDisk();
  }

  Future<void> setEmailDomain(String domain) async {
    final cleaned = domain.trim().replaceFirst(RegExp(r'^@'), '');
    state = state.copyWith(
      emailDomain: cleaned,
      statusMessage: cleaned.isEmpty
          ? (_isZh ? '已清除自定义转发域名' : 'Cleared custom domain')
          : (_isZh ? '自定义转发域名已设为 @$cleaned' : 'Custom domain set to @$cleaned'),
    );
    await _saveToDisk();
  }

  Future<void> setAutoSync(bool enabled) async {
    state = state.copyWith(autoSyncOnExitChange: enabled);
    await _saveToDisk();
  }

  Future<void> selectIdentity(String id) async {
    state = state.copyWith(
      activeId: id,
      statusMessage: _isZh ? '已切换当前身份' : 'Switched active persona',
    );
    await _saveToDisk();
    if (state.autoSyncSystemEnv && Platform.isWindows) {
      unawaited(syncSystemEnvironment(interactive: false));
    }
  }

  Future<void> deleteIdentity(String id) async {
    final next = state.records.where((r) => r.id != id).toList();
    state = state.copyWith(
      records: next,
      activeId: next.isEmpty ? null : next.first.id,
      statusMessage: _isZh ? '已移除该历史身份' : 'Removed persona from vault',
    );
    await _saveToDisk();
  }

  Future<void> updateActivePersona({
    String? fullName,
    String? username,
    String? email,
    String? emailSource,
    String? phone,
    String? dob,
    String? street,
    String? postalCode,
  }) async {
    final active = state.activeRecord;
    if (active == null) return;
    final updatedRec = active.copyWith(
      fullName: fullName,
      nativeName: fullName != null ? '' : null,
      latinName: fullName != null ? '' : null,
      username: username,
      email: email,
      emailSource: emailSource,
      phone: phone,
      dob: dob,
      street: street,
      postalCode: postalCode,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
    final next = [
      for (final r in state.records) r.id == active.id ? updatedRec : r,
    ];
    state = state.copyWith(
      records: next,
      statusMessage: _isZh ? '已更新身份资料' : 'Updated persona details',
    );
    await _saveToDisk();
  }

  Future<void> addAccount({
    required String serviceName,
    required String loginUrl,
    required String email,
    String username = '',
    String password = '',
  }) async {
    final active = state.activeRecord;
    if (active == null || serviceName.trim().isEmpty) return;
    final acct = IdentityAccount(
      id: 'acct_${randomHex(8)}',
      serviceName: serviceName.trim(),
      loginUrl: loginUrl.trim(),
      email: email.trim().isEmpty ? active.email : email.trim(),
      username: username.trim().isEmpty ? active.username : username.trim(),
      password: password.trim().isEmpty
          ? generateStrongPassword(18)
          : password.trim(),
      status: 'pending',
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
    final updatedRec = active.copyWith(accounts: [acct, ...active.accounts]);
    state = state.copyWith(
      records: [
        for (final r in state.records) r.id == active.id ? updatedRec : r,
      ],
      statusMessage: _isZh
          ? '已添加账号: ${acct.serviceName}'
          : 'Added account: ${acct.serviceName}',
    );
    await _saveToDisk();
  }

  Future<void> toggleAccountStatus(String accountId) async {
    final active = state.activeRecord;
    if (active == null) return;
    final updatedRec = active.copyWith(
      accounts: [
        for (final a in active.accounts)
          a.id == accountId
              ? a.copyWith(status: a.status == 'active' ? 'pending' : 'active')
              : a,
      ],
    );
    state = state.copyWith(
      records: [
        for (final r in state.records) r.id == active.id ? updatedRec : r,
      ],
    );
    await _saveToDisk();
  }

  Future<void> deleteAccount(String accountId) async {
    final active = state.activeRecord;
    if (active == null) return;
    final updatedRec = active.copyWith(
      accounts: active.accounts.where((a) => a.id != accountId).toList(),
    );
    state = state.copyWith(
      records: [
        for (final r in state.records) r.id == active.id ? updatedRec : r,
      ],
      statusMessage: _isZh ? '已删除账号' : 'Deleted account',
    );
    await _saveToDisk();
  }

  // ---- Built-in Multi-Provider Instant Temp Mail ----

  static const _tempMailIoHeaders = <String, String>{
    'Application-Name': 'web',
    'Application-Version': '4.0.0',
    'X-CORS-Header': 'iaWg3pchvFx48fY',
    'Origin': 'https://temp-mail.io',
    'Referer': 'https://temp-mail.io/',
    'Accept': 'application/json, text/plain, */*',
  };

  static const _maildropHeaders = <String, String>{
    'Origin': 'https://maildrop.cc',
    'Referer': 'https://maildrop.cc/',
    'Accept': 'application/json',
  };

  Future<TempMailbox?> createTempMail({
    String provider = 'auto',
    String customPrefix = '',
  }) async {
    state = state.copyWith(
      mailBusy: true,
      statusMessage: _isZh ? '正在生成一次性邮箱...' : 'Creating disposable inbox...',
    );
    final dio = _buildDio(useProxy: true, timeout: const Duration(seconds: 10));
    final order = provider == 'auto'
        ? const ['tempmail_io', 'maildrop', 'guerrillamail']
        : [
            provider,
            for (final p0 in const ['tempmail_io', 'maildrop', 'guerrillamail'])
              if (p0 != provider) p0,
          ];
    final cleanPre = customPrefix
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]'), '');
    String lastErr = _isZh ? '无可用临时邮箱服务' : 'No disposable mail provider available';

    for (final prov in order) {
      try {
        TempMailbox? box;
        if (prov == 'tempmail_io') {
          Map<String, dynamic> payload = {
            'min_name_length': 8,
            'max_name_length': 11,
          };
          if (cleanPre.isNotEmpty) {
            final dr = await dio.get<dynamic>(
              'https://api.internal.temp-mail.io/api/v3/domains',
              options: Options(headers: _tempMailIoHeaders),
            );
            if (dr.statusCode == 200 && dr.data is Map) {
              final dlist = (dr.data['domains'] as List?) ?? const [];
              if (dlist.isNotEmpty && dlist.first is Map) {
                payload = {'name': cleanPre, 'domain': dlist.first['name']};
              }
            }
          }
          final r = await dio.post<dynamic>(
            'https://api.internal.temp-mail.io/api/v3/email/new',
            data: payload,
            options: Options(headers: _tempMailIoHeaders),
          );
          if (r.statusCode == 200 && r.data is Map) {
            final mail = (r.data['email'] ?? '').toString().trim();
            if (mail.isNotEmpty) {
              box = TempMailbox(
                email: mail,
                provider: 'tempmail_io',
                providerLabel: 'TempMail.io',
                token: (r.data['token'] ?? '').toString(),
                createdAt: DateTime.now().toUtc().toIso8601String(),
              );
            }
          }
        } else if (prov == 'maildrop') {
          final mb = cleanPre.isNotEmpty
              ? cleanPre.replaceAll(RegExp(r'[^a-z0-9]'), '')
              : 'mx${randomHex(8)}';
          final r = await dio.post<dynamic>(
            'https://api.maildrop.cc/graphql',
            data: {'query': '{ inbox(mailbox: "$mb") { id } }'},
            options: Options(headers: _maildropHeaders),
          );
          if (r.statusCode == 200 &&
              r.data is Map &&
              !(r.data as Map).containsKey('errors')) {
            box = TempMailbox(
              email: '$mb@maildrop.cc',
              provider: 'maildrop',
              providerLabel: 'Maildrop.cc',
              mailbox: mb,
              createdAt: DateTime.now().toUtc().toIso8601String(),
            );
          }
        } else if (prov == 'guerrillamail') {
          final r = await dio.get<dynamic>(
            'https://api.guerrillamail.com/ajax.php',
            queryParameters: {'f': 'get_email_address', 'lang': 'en'},
          );
          if (r.statusCode == 200 && r.data is Map) {
            final mail = (r.data['email_addr'] ?? '').toString().trim();
            final sid = (r.data['sid_token'] ?? '').toString();
            if (mail.isNotEmpty) {
              box = TempMailbox(
                email: mail,
                provider: 'guerrillamail',
                providerLabel: 'GuerrillaMail',
                sidToken: sid,
                createdAt: DateTime.now().toUtc().toIso8601String(),
              );
            }
          }
        }
        if (box != null) {
          final hist = [
            box,
            for (final h in state.tempMailHistory)
              if (h.email != box.email) h,
          ].take(12).toList();
          state = state.copyWith(
            mailBusy: false,
            currentTempMail: box,
            tempMailHistory: hist,
            tempMessages: const [],
            statusMessage: _isZh
                ? '已生成一次性邮箱: ${box.email} (${box.providerLabel})'
                : 'Created inbox: ${box.email} (${box.providerLabel})',
          );
          await _saveToDisk();
          return box;
        }
      } catch (e) {
        lastErr = '$prov: $e';
      }
    }
    state = state.copyWith(
      mailBusy: false,
      statusMessage: _isZh ? '生成失败: $lastErr' : 'Failed: $lastErr',
    );
    return null;
  }

  Future<void> selectTempMailbox(String email) async {
    for (final h in state.tempMailHistory) {
      if (h.email == email) {
        state = state.copyWith(
          currentTempMail: h,
          tempMessages: const [],
          statusMessage: _isZh ? '已切换到 $email' : 'Switched to $email',
        );
        await _saveToDisk();
        await fetchTempMessages();
        return;
      }
    }
  }

  Future<void> deleteTempMailbox(String email) async {
    final target = state.tempMailHistory
        .where((h) => h.email == email)
        .firstOrNull;
    // Best-effort remote deletion for TempMail.io when token is available
    if (target != null &&
        target.provider == 'tempmail_io' &&
        target.token.isNotEmpty) {
      final dio = _buildDio(useProxy: true, timeout: const Duration(seconds: 5));
      unawaited(
        dio
            .delete<dynamic>(
              'https://api.internal.temp-mail.io/api/v3/email/${target.email}',
              data: {'token': target.token},
              options: Options(headers: _tempMailIoHeaders),
            )
            .catchError((_) => Response(requestOptions: RequestOptions())),
      );
    }

    final remaining = state.tempMailHistory
        .where((h) => h.email != email)
        .toList();
    final removingCurrent = state.currentTempMail?.email == email;
    final nextCur = removingCurrent
        ? (remaining.isNotEmpty ? remaining.first : null)
        : state.currentTempMail;

    state = state.copyWith(
      currentTempMail: nextCur,
      clearCurrentTempMail: nextCur == null,
      tempMailHistory: remaining,
      tempMessages: removingCurrent ? const [] : state.tempMessages,
      statusMessage: _isZh ? '已删除旧邮箱: $email' : 'Removed inbox: $email',
    );
    await _saveToDisk();
  }

  Future<void> clearAllTempMailboxes() async {
    state = state.copyWith(
      clearCurrentTempMail: true,
      tempMailHistory: const [],
      tempMessages: const [],
      statusMessage: _isZh ? '已清空所有一次性邮箱' : 'Cleared all disposable inboxes',
    );
    await _saveToDisk();
  }

  Future<void> fetchTempMessages() async {
    final box = state.currentTempMail;
    if (box == null) return;
    state = state.copyWith(mailBusy: true);
    final dio = _buildDio(useProxy: true, timeout: const Duration(seconds: 10));
    try {
      final msgs = <TempMailMessage>[];
      if (box.provider == 'tempmail_io') {
        // TempMail.io rejects percent-encoded `%40` with HTTP 400 ("Email not found");
        // keep literal `@` in the path segment and include its required web headers.
        final safeEmail = box.email.trim().replaceAll(RegExp(r'[^A-Za-z0-9@._+\-]'), '');
        final r = await dio.get<dynamic>(
          'https://api.internal.temp-mail.io/api/v3/email/$safeEmail/messages',
          options: Options(
            headers: _tempMailIoHeaders,
            validateStatus: (code) => code != null && code < 500,
          ),
        );
        if (r.statusCode == 400 || r.statusCode == 404) {
          state = state.copyWith(
            mailBusy: false,
            tempMessages: const [],
            statusMessage: _isZh
                ? '该一次性邮箱已过期或被服务端清理 (${box.email})，请点“删除”或“一键生成”换新邮箱'
                : 'Inbox expired on server (${box.email}). Delete it or generate a new one.',
          );
          return;
        }
        if (r.statusCode == 200 && r.data is List) {
          for (final item in (r.data as List).take(15)) {
            if (item is! Map) continue;
            final subj = (item['subject'] ?? '(No Subject)').toString();
            final txt = (item['body_text'] ?? '').toString();
            final html = (item['body_html'] ?? '').toString();
            final stripped = _stripHtml(html);
            final combined = '$subj\n$txt\n$stripped';
            msgs.add(
              TempMailMessage(
                id: (item['id'] ?? '').toString(),
                from: (item['from'] ?? '').toString(),
                subject: subj,
                snippet: (txt.isNotEmpty ? txt : stripped).length > 200
                    ? (txt.isNotEmpty ? txt : stripped).substring(0, 200)
                    : (txt.isNotEmpty ? txt : stripped),
                otpCodes: extractOtpCodes(combined),
                verifyLinks: extractVerifyLinks('$txt\n$html'),
              ),
            );
          }
        }
      } else if (box.provider == 'maildrop') {
        final mb = box.mailbox.isNotEmpty
            ? box.mailbox
            : box.email.split('@').first;
        final r = await dio.post<dynamic>(
          'https://api.maildrop.cc/graphql',
          data: {
            'query': '{ inbox(mailbox: "$mb") { id headerfrom subject date } }',
          },
          options: Options(headers: _maildropHeaders),
        );
        final list =
            ((r.data is Map ? r.data['data'] : null)?['inbox'] as List?) ??
            const [];
        for (final item in list.take(10)) {
          if (item is! Map) continue;
          final mid = (item['id'] ?? '').toString();
          var bodyTxt = '';
          var bodyHtml = '';
          if (mid.isNotEmpty) {
            final mr = await dio.post<dynamic>(
              'https://api.maildrop.cc/graphql',
              data: {
                'query':
                    '{ message(mailbox: "$mb", id: "$mid") { data html } }',
              },
              options: Options(headers: _maildropHeaders),
            );
            final msgObj = (mr.data is Map ? mr.data['data'] : null)?['message'];
            if (msgObj is Map) {
              bodyTxt = (msgObj['data'] ?? '').toString();
              bodyHtml = (msgObj['html'] ?? '').toString();
            }
          }
          final subj = (item['subject'] ?? '(No Subject)').toString();
          final stripped = _stripHtml(bodyHtml);
          final combined = '$subj\n$bodyTxt\n$stripped';
          msgs.add(
            TempMailMessage(
              id: mid,
              from: (item['headerfrom'] ?? '').toString(),
              subject: subj,
              snippet: (bodyTxt.isNotEmpty ? bodyTxt : stripped).length > 200
                  ? (bodyTxt.isNotEmpty ? bodyTxt : stripped).substring(0, 200)
                  : (bodyTxt.isNotEmpty ? bodyTxt : stripped),
              otpCodes: extractOtpCodes(combined),
              verifyLinks: extractVerifyLinks('$bodyTxt\n$bodyHtml'),
            ),
          );
        }
      } else if (box.provider == 'guerrillamail') {
        final r = await dio.get<dynamic>(
          'https://api.guerrillamail.com/ajax.php',
          queryParameters: {
            'f': 'get_email_list',
            'offset': 0,
            'sid_token': box.sidToken,
          },
        );
        final list = (r.data is Map ? r.data['list'] as List? : null) ?? const [];
        for (final item in list.take(12)) {
          if (item is! Map) continue;
          final mid = (item['mail_id'] ?? '').toString();
          final subj = (item['mail_subject'] ?? '').toString();
          if (mid == '1' &&
              subj.toLowerCase().contains('welcome to guerrilla mail')) {
            continue;
          }
          var html = (item['mail_excerpt'] ?? '').toString();
          if (mid.isNotEmpty) {
            final mr = await dio.get<dynamic>(
              'https://api.guerrillamail.com/ajax.php',
              queryParameters: {
                'f': 'fetch_email',
                'email_id': mid,
                'sid_token': box.sidToken,
              },
            );
            if (mr.data is Map && mr.data['mail_body'] != null) {
              html = mr.data['mail_body'].toString();
            }
          }
          final stripped = _stripHtml(html);
          msgs.add(
            TempMailMessage(
              id: mid,
              from: (item['mail_from'] ?? '').toString(),
              subject: subj.isEmpty ? '(No Subject)' : subj,
              snippet: stripped.length > 200
                  ? stripped.substring(0, 200)
                  : stripped,
              otpCodes: extractOtpCodes('$subj\n$stripped'),
              verifyLinks: extractVerifyLinks(html),
            ),
          );
        }
      }
      state = state.copyWith(
        mailBusy: false,
        tempMessages: msgs,
        statusMessage: msgs.isEmpty
            ? (_isZh ? '收件箱暂无新邮件 (${box.email})' : 'Inbox empty (${box.email})')
            : (_isZh ? '已收到 ${msgs.length} 封邮件' : 'Received ${msgs.length} message(s)'),
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final hint = code != null
          ? 'HTTP $code'
          : (e.type == DioExceptionType.connectionTimeout ||
                  e.type == DioExceptionType.receiveTimeout
              ? (_isZh ? '连接超时，请检查代理或切换其他邮箱源' : 'Timeout — check proxy or switch provider')
              : (e.message ?? e.type.name));
      state = state.copyWith(
        mailBusy: false,
        statusMessage: _isZh ? '拉取邮件失败 ($hint)' : 'Fetch failed ($hint)',
      );
    } catch (e) {
      state = state.copyWith(
        mailBusy: false,
        statusMessage: _isZh ? '拉取邮件失败: $e' : 'Fetch failed: $e',
      );
    }
  }

  // ---- Desktop C++ Camoucat Anti-Detect Browser Launcher ----

  Future<void> launchIsolatedBrowser({String? url}) async {
    final active = state.activeRecord;
    final targetUrl = (url != null && url.trim().isNotEmpty)
        ? url.trim()
        : 'https://www.browserscan.net/';
    if (active == null) {
      await syncForCurrentExit();
    }
    final rec = state.activeRecord;
    if (rec == null) return;

    if (!Platform.isWindows) {
      final uri = Uri.tryParse(targetUrl);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }

    state = state.copyWith(
      browserBusy: true,
      statusMessage: _isZh
          ? '正在拉起 C++ 反检测隔离浏览器 (${rec.fullName} · ${rec.timezone})...'
          : 'Launching C++ isolated browser (${rec.fullName} · ${rec.timezone})...',
    );
    try {
      final home = await appPath.homeDirPath;
      final exeDir = appPath.executableDirPath;
      final port = _activeMixedPort > 0 ? _activeMixedPort : 7890;
      final proxyUrl = 'http://127.0.0.1:$port';
      final cred = ref.read(hostCredentialProvider);
      final profileDir = p.join(home, 'identity_profiles', rec.id);
      await Directory(profileDir).create(recursive: true);

      final specPayload = <String, dynamic>{
        'identity_id': rec.id,
        'profile_dir': profileDir,
        'proxy_url': proxyUrl,
        'url': targetUrl,
        'exit_ip': rec.exitIp,
        'country_code': rec.countryCode,
        'city': rec.city,
        'timezone': rec.timezone,
        'locale': rec.locale,
        'latitude': rec.latitude,
        'longitude': rec.longitude,
      };
      if (cred.isNotEmpty) {
        final sep = cred.indexOf(':');
        if (sep > 0) {
          specPayload['proxy_username'] = cred.substring(0, sep);
          specPayload['proxy_password'] = cred.substring(sep + 1);
        } else {
          specPayload['proxy_username'] = cred;
        }
      }

      final specFile = File(p.join(profileDir, 'launch_spec.json'));
      await specFile.writeAsString(jsonEncode(specPayload));

      final sidecarExe = File(p.join(exeDir, 'VeilBrowser.exe'));
      if (await sidecarExe.exists()) {
        await Process.start(
          sidecarExe.path,
          ['--spec', specFile.path],
          mode: ProcessStartMode.detached,
        );
        state = state.copyWith(
          browserBusy: false,
          statusMessage: _isZh
              ? '已启动专属隔离浏览器 (${rec.countryCode}/${rec.city})'
              : 'Launched isolated browser (${rec.countryCode}/${rec.city})',
        );
        return;
      }

      state = state.copyWith(
        browserBusy: false,
        statusMessage: _isZh
            ? '未找到 VeilBrowser.exe（请确认与 Veil.exe 在同目录）'
            : 'VeilBrowser.exe not found next to Veil.exe',
      );
    } catch (e) {
      state = state.copyWith(
        browserBusy: false,
        statusMessage: _isZh ? '启动隔离浏览器失败: $e' : 'Browser launch failed: $e',
      );
    }
  }
}
