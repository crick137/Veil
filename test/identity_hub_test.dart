import 'dart:io';
import 'dart:math';

import 'package:fl_clash/views/identity/identity_controller.dart';
import 'package:fl_clash/views/identity/identity_l10n.dart';
import 'package:fl_clash/views/identity/real_identity_engine.dart';
import 'package:fl_clash/views/identity/system_env_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Identity Studio pure logic', () {
    test('extractOtpCodes finds 4-8 digit codes and ignores years', () {
      const sample =
          'Copyright 2026 Acme Inc. Your verification code is 849201. Do not share.';
      final codes = extractOtpCodes(sample);
      expect(codes, contains('849201'));
      expect(codes, isNot(contains('2026')));
    });

    test('extractVerifyLinks picks verification URLs and skips plain links', () {
      const html = '''
        <a href="https://example.com/about">About Us</a>
        <a href="https://accounts.example.com/verify-email?token=abc123xyz">Verify Now</a>
      ''';
      final links = extractVerifyLinks(html);
      expect(links, hasLength(1));
      expect(links.first, contains('verify-email?token=abc123xyz'));
    });

    test('IdentityHubState has no preset emailDomain by default', () {
      const st = IdentityHubState();
      expect(st.emailDomain, isEmpty);
      expect(st.records, isEmpty);
      expect(st.autoSyncSystemEnv, isFalse);
    });

    test('IdentityRecord roundtrips JSON with realistic persona fields', () {
      final rec = IdentityRecord(
        id: 'tw_1234',
        matchKey: 'TW|Taipei|Asia/Taipei',
        countryCode: 'TW',
        city: 'Taipei',
        district: '大安區',
        state: 'Taiwan',
        timezone: 'Asia/Taipei',
        locale: 'zh-TW',
        exitIp: '61.228.65.53',
        isp: 'Chunghwa Telecom',
        purity: 'RESIDENTIAL',
        latitude: 25.041691,
        longitude: 121.551055,
        fullName: '林品睿 (Pin-Jui Lin)',
        nativeName: '林品睿',
        latinName: 'Pin-Jui Lin',
        gender: 'Male',
        occupation: '軟體工程師 / Software Engineer',
        nationalId: 'A123456789',
        addressSource: 'osm',
        username: 'pinjui.lin96',
        email: '',
        emailSource: '',
        password: 'TestPassword!99',
        phone: '+886 912-345-678',
        dob: '1996-05-12',
        street: '臺北市大安區忠孝東路四段183號',
        postalCode: '106',
        updatedAt: '2026-12-25T00:00:00Z',
        accounts: const [],
      );

      final parsed = IdentityRecord.fromJson(rec.toJson());
      expect(parsed.id, rec.id);
      expect(parsed.nativeName, '林品睿');
      expect(parsed.latinName, 'Pin-Jui Lin');
      expect(parsed.addressSource, 'osm');
      expect(parsed.displayNameForLang('zh'), '林品睿 (Pin-Jui Lin)');
      expect(parsed.displayNameForLang('en'), 'Pin-Jui Lin (林品睿)');
      expect(parsed.email, isEmpty);
      expect(parsed.accounts, isEmpty);

      final updated = parsed.copyWith(
        accounts: [
          IdentityAccount(
            id: 'acc_1',
            serviceName: 'GitHub',
            loginUrl: 'https://github.com/login',
            email: 'temp99@maildrop.cc',
            username: 'pinjui.lin96',
            password: 'TestPassword!99',
            status: 'active',
            updatedAt: '2026-12-25T00:05:00Z',
          ),
        ],
      );
      final parsed2 = IdentityRecord.fromJson(updated.toJson());
      expect(parsed2.accounts, hasLength(1));
      expect(parsed2.accounts.first.serviceName, 'GitHub');
    });
  });

  group('Real 28-country persona synthesis', () {
    test('CN exit IP generates authentic Chinese identity, never US fallback', () async {
      final p = await synthesizeRealisticPersona(
        countryCode: 'CN',
        detectedCity: 'Shanghai',
        detectedState: 'Shanghai',
        detectedPostal: '',
        detectedTimezone: 'Asia/Shanghai',
        detectedLat: 31.2304,
        detectedLon: 121.4737,
        rng: Random(42),
        allowLiveOsm: false,
      );
      expect(p.countryCode, 'CN');
      expect(p.locale, 'zh-CN');
      expect(p.phone, startsWith('+86 1'));
      expect(p.address.postalCode, matches(RegExp(r'^\d{6}$')));
      expect(p.nativeName, isNot(p.latinName));
      expect(p.nationalId, matches(RegExp(r'^\d{17}[\dX]$')));
    });

    test('JP, TW, HK, KR, US, GB, DE, FR, SG all match real locale rules', () async {
      final cases = <String, (String locale, String dialPrefix)>{
        'JP': ('ja-JP', '+81 '),
        'TW': ('zh-TW', '+886 9'),
        'HK': ('zh-HK', '+852 '),
        'KR': ('ko-KR', '+82 10-'),
        'US': ('en-US', '+1 ('),
        'GB': ('en-GB', '+44 7'),
        'DE': ('de-DE', '+49 1'),
        'FR': ('fr-FR', '+33 '),
        'SG': ('en-SG', '+65 '),
      };
      for (final entry in cases.entries) {
        final p = await synthesizeRealisticPersona(
          countryCode: entry.key,
          detectedCity: '',
          detectedState: '',
          detectedPostal: '',
          detectedTimezone: '',
          detectedLat: 0,
          detectedLon: 0,
          rng: Random(entry.key.hashCode),
          allowLiveOsm: false,
        );
        expect(p.locale, entry.value.$1, reason: 'locale for ${entry.key}');
        expect(
          p.phone,
          startsWith(entry.value.$2),
          reason: 'phone format for ${entry.key}',
        );
        expect(p.address.street, isNotEmpty);
        expect(p.address.city, isNotEmpty);
        expect(p.nationalId, isNotEmpty);
      }
    });
  });

  group('7-language Identity localization', () {
    test('translates nav title and core actions across all 7 supported locales', () {
      expect(IdentityStrings.fromCode('zh_CN').navTitle, '身份');
      expect(IdentityStrings.fromCode('en').navTitle, 'Identity');
      expect(IdentityStrings.fromCode('ja').navTitle, 'アイデンティティ');
      expect(IdentityStrings.fromCode('ko').navTitle, '신원');
      expect(IdentityStrings.fromCode('ru').navTitle, 'Личность');
      expect(IdentityStrings.fromCode('fr').navTitle, 'Identité');
      expect(IdentityStrings.fromCode('es').navTitle, 'Identidad');

      expect(
        IdentityStrings.fromCode('en').syncSystemBtn,
        'Sync Entire System Env',
      );
      expect(
        IdentityStrings.fromCode('zh').syncSystemBtn,
        '一键同步整个系统环境',
      );
    });
  });

  group('Windows System Environment Synchronizer', () {
    test('maps IANA timezones & countries to official Windows IDs', () {
      expect(
        resolveWindowsTimezone('Asia/Tokyo', 'JP'),
        'Tokyo Standard Time',
      );
      expect(
        resolveWindowsTimezone('Asia/Taipei', 'TW'),
        'Taipei Standard Time',
      );
      expect(
        resolveWindowsTimezone('America/Los_Angeles', 'US'),
        'Pacific Standard Time',
      );
      expect(
        resolveWindowsTimezone('Asia/Shanghai', 'CN'),
        'China Standard Time',
      );
      expect(countryToWindowsGeoId['US'], 244);
      expect(countryToWindowsGeoId['JP'], 122);
      expect(countryToWindowsGeoId['TW'], 237);
      expect(countryToWindowsGeoId['CN'], 45);
    });

    test('inspectHost reads live Windows host environment cleanly via Win32 FFI (<250ms, zero PowerShell)', () async {
      if (!Platform.isWindows) return;
      const sync = SystemEnvSynchronizer();
      final sw = Stopwatch()..start();
      final snap = await sync.inspectHost();
      sw.stop();
      expect(snap.supported, isTrue);
      expect(snap.windowsTimezone, isNotEmpty);
      expect(snap.culture, isNotEmpty);
      expect(snap.geoId, greaterThan(0));
      expect(snap.languages, isNotEmpty);
      expect(sw.elapsedMilliseconds, lessThan(250));
    });
  });

  group('Disposable inbox state & bundled CA root integrity', () {
    test('IdentityHubState copyWith can clear currentTempMail cleanly', () {
      final box = TempMailbox(
        email: 'testbox@maildrop.cc',
        provider: 'maildrop',
        providerLabel: 'Maildrop.cc',
        mailbox: 'testbox',
        createdAt: '2026-12-25T00:00:00Z',
      );
      final st = IdentityHubState(
        currentTempMail: box,
        tempMailHistory: [box],
      );
      final cleared = st.copyWith(
        clearCurrentTempMail: true,
        tempMailHistory: const [],
      );
      expect(cleared.currentTempMail, isNull);
      expect(cleared.tempMailHistory, isEmpty);
    });

    test('bundled ca-certificates.crt loads into Dart SecurityContext without error', () {
      final certFile = File('concord/assets/ca-certificates.crt');
      expect(certFile.existsSync(), isTrue);
      final bytes = certFile.readAsBytesSync();
      expect(bytes.length, greaterThan(100000));
      final ctx = SecurityContext(withTrustedRoots: false);
      ctx.setTrustedCertificatesBytes(bytes);
    });
  });
}
