import 'dart:async';
import 'dart:io';

import 'package:circle_flags/circle_flags.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'identity_controller.dart';
import 'identity_l10n.dart';
import 'system_env_sync.dart';

const _quickServices = [
  ('Google', 'https://accounts.google.com/'),
  ('GitHub', 'https://github.com/login'),
  ('ChatGPT', 'https://chatgpt.com/'),
  ('X', 'https://x.com/i/flow/login'),
  ('Discord', 'https://discord.com/login'),
  ('Telegram', 'https://web.telegram.org/'),
  ('Reddit', 'https://www.reddit.com/login/'),
  ('Notion', 'https://www.notion.so/login'),
];

class IdentityView extends ConsumerStatefulWidget {
  const IdentityView({super.key});

  @override
  ConsumerState<IdentityView> createState() => _IdentityViewState();
}

class _IdentityViewState extends ConsumerState<IdentityView> {
  late final ScrollController _controller;
  Timer? _autoPollTimer;
  bool _autoPoll = false;
  String _selectedTmProvider = 'auto';

  @override
  void initState() {
    super.initState();
    _controller = sheetScrollController(context);
  }

  @override
  void dispose() {
    _autoPollTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _copy(IdentityStrings s, String label, String text) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    dialogs.showBanner(s.copiedBanner(label, text), level: BannerLevel.success);
  }

  void _toggleAutoPoll(IdentityStrings s) {
    if (_autoPoll) {
      _autoPollTimer?.cancel();
      _autoPollTimer = null;
      setState(() => _autoPoll = false);
    } else {
      setState(() => _autoPoll = true);
      unawaited(ref.read(identityHubProvider.notifier).fetchTempMessages());
      _autoPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (mounted) {
          unawaited(ref.read(identityHubProvider.notifier).fetchTempMessages());
        }
      });
      dialogs.showBanner(s.autoPollStarted, level: BannerLevel.success);
    }
  }

  Future<void> _showEmailPickerDialog(
    IdentityStrings s,
    IdentityHubState st,
  ) async {
    final active = st.activeRecord;
    if (active == null) return;
    final notifier = ref.read(identityHubProvider.notifier);
    final customCtrl = TextEditingController(text: active.email);
    final hasDomain = st.emailDomain.trim().isNotEmpty;
    String mode = hasDomain
        ? 'domain_random'
        : (st.currentTempMail != null ? 'tempmail_cur' : 'tempmail_new');

    await dialogs.showCommonDialog<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setModal) {
          return AlertDialog(
            title: s.pickEmailTitle,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(s.cancel),
              ),
              FilledButton(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  final dom = st.emailDomain.trim();
                  final base = active.username
                      .toLowerCase()
                      .replaceAll(RegExp(r'[^a-z0-9._-]'), '');
                  if (mode == 'domain_random' && dom.isNotEmpty) {
                    final mail = '$base.${randomHex(4)}@$dom';
                    await notifier.updateActivePersona(
                      email: mail,
                      emailSource: s.domainAlias,
                    );
                    _copy(s, s.emailShort, mail);
                  } else if (mode == 'tempmail_new') {
                    final box = await notifier.createTempMail(
                      provider: _selectedTmProvider,
                    );
                    if (box != null) {
                      await notifier.updateActivePersona(
                        email: box.email,
                        emailSource: box.providerLabel,
                      );
                      _copy(s, s.tempMailTitle, box.email);
                    }
                  } else if (mode == 'tempmail_cur' &&
                      st.currentTempMail != null) {
                    final mail = st.currentTempMail!.email;
                    await notifier.updateActivePersona(
                      email: mail,
                      emailSource: st.currentTempMail!.providerLabel,
                    );
                    _copy(s, s.tempMailTitle, mail);
                  } else {
                    final raw = customCtrl.text.trim();
                    if (raw.contains('@')) {
                      await notifier.updateActivePersona(
                        email: raw,
                        emailSource: s.manualInput,
                      );
                      _copy(s, s.emailShort, raw);
                    }
                  }
                },
                child: Text(s.apply),
              ),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (hasDomain)
                      Chip(
                        label: '@${st.emailDomain}',
                        selected: mode == 'domain_random',
                        onPressed: () => setModal(() => mode = 'domain_random'),
                      ),
                    Chip(
                      label: s.createTempOption,
                      selected: mode == 'tempmail_new',
                      onPressed: () => setModal(() => mode = 'tempmail_new'),
                    ),
                    if (st.currentTempMail != null)
                      Chip(
                        label: s.useCurrentTemp,
                        selected: mode == 'tempmail_cur',
                        onPressed: () => setModal(() => mode = 'tempmail_cur'),
                      ),
                    Chip(
                      label: s.manualEmail,
                      selected: mode == 'custom',
                      onPressed: () => setModal(() => mode = 'custom'),
                    ),
                  ],
                ),
                if (mode == 'custom')
                  TextField(
                    controller: customCtrl,
                    decoration: InputDecoration(hintText: s.manualEmailHint),
                  ),
              ],
            ),
          );
        },
      ),
    );
    customCtrl.dispose();
  }

  Future<void> _showEditPersonaDialog(
    IdentityStrings s,
    IdentityRecord active,
  ) async {
    final nameCtrl = TextEditingController(text: active.fullName);
    final emailCtrl = TextEditingController(text: active.email);
    final phoneCtrl = TextEditingController(text: active.phone);
    final dobCtrl = TextEditingController(text: active.dob);
    final streetCtrl = TextEditingController(text: active.street);
    final zipCtrl = TextEditingController(text: active.postalCode);

    await dialogs.showCommonDialog<void>(
      context: context,
      child: AlertDialog(
        title: s.editProfileTitle,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(identityHubProvider.notifier).updateActivePersona(
                fullName: nameCtrl.text.trim().isNotEmpty
                    ? nameCtrl.text.trim()
                    : null,
                email: emailCtrl.text.trim().contains('@')
                    ? emailCtrl.text.trim()
                    : null,
                phone: phoneCtrl.text.trim().isNotEmpty
                    ? phoneCtrl.text.trim()
                    : null,
                dob: dobCtrl.text.trim().isNotEmpty
                    ? dobCtrl.text.trim()
                    : null,
                street: streetCtrl.text.trim().isNotEmpty
                    ? streetCtrl.text.trim()
                    : null,
                postalCode: zipCtrl.text.trim().isNotEmpty
                    ? zipCtrl.text.trim()
                    : null,
              );
            },
            child: Text(s.save),
          ),
        ],
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(hintText: s.fieldName),
              ),
              TextField(
                controller: emailCtrl,
                decoration: InputDecoration(hintText: s.fieldEmail),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: InputDecoration(hintText: s.fieldPhone),
              ),
              TextField(
                controller: dobCtrl,
                decoration: InputDecoration(hintText: s.fieldDob),
              ),
              TextField(
                controller: streetCtrl,
                decoration: InputDecoration(hintText: s.fieldStreet),
              ),
              TextField(
                controller: zipCtrl,
                decoration: InputDecoration(hintText: s.fieldZip),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    dobCtrl.dispose();
    streetCtrl.dispose();
    zipCtrl.dispose();
  }

  Future<void> _showAddAccountDialog(
    IdentityStrings s,
    IdentityHubState st,
  ) async {
    final active = st.activeRecord;
    if (active == null) return;
    final svcCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final mailCtrl = TextEditingController(text: active.email);
    final passCtrl = TextEditingController();
    final hasDomain = st.emailDomain.trim().isNotEmpty;
    String mailMode = active.email.isNotEmpty
        ? 'identity'
        : (st.currentTempMail != null ? 'temp_cur' : 'temp_new');
    if (mailMode == 'temp_cur') {
      mailCtrl.text = st.currentTempMail?.email ?? '';
    }

    void syncMail(String nextMode) {
      mailMode = nextMode;
      if (nextMode == 'identity') {
        mailCtrl.text = active.email;
      } else if (nextMode == 'domain' && hasDomain) {
        final tag = svcCtrl.text
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]'), '');
        final safeTag = tag.isEmpty
            ? 'app'
            : (tag.length > 6 ? tag.substring(0, 6) : tag);
        final base = active.username
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9._-]'), '');
        mailCtrl.text =
            '$base.$safeTag${randomHex(3)}@${st.emailDomain.trim()}';
      } else if (nextMode == 'temp_cur') {
        mailCtrl.text = st.currentTempMail?.email ?? '';
      } else if (nextMode == 'custom') {
        mailCtrl.text = '';
      }
    }

    await dialogs.showCommonDialog<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setModal) {
          return AlertDialog(
            title: s.addWebsiteAccount,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(s.cancel),
              ),
              FilledButton(
                onPressed: () async {
                  final svc = svcCtrl.text.trim();
                  if (svc.isEmpty) return;
                  Navigator.of(ctx).pop();
                  var emailToUse = mailCtrl.text.trim();
                  if (mailMode == 'temp_new') {
                    final box = await ref
                        .read(identityHubProvider.notifier)
                        .createTempMail(provider: _selectedTmProvider);
                    if (box != null) emailToUse = box.email;
                  }
                  await ref.read(identityHubProvider.notifier).addAccount(
                    serviceName: svc,
                    loginUrl: urlCtrl.text.trim(),
                    email: emailToUse,
                    password: passCtrl.text.trim(),
                  );
                },
                child: Text(s.saveAccount),
              ),
            ],
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final (name, url) in _quickServices)
                        Chip(
                          label: name,
                          onPressed: () => setModal(() {
                            svcCtrl.text = name;
                            urlCtrl.text = url;
                            syncMail(mailMode);
                          }),
                        ),
                    ],
                  ),
                  TextField(
                    controller: svcCtrl,
                    decoration: InputDecoration(hintText: s.serviceNameHint),
                  ),
                  TextField(
                    controller: urlCtrl,
                    decoration: InputDecoration(hintText: s.urlHint),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (active.email.isNotEmpty)
                        Chip(
                          label: s.useIdentityEmail,
                          selected: mailMode == 'identity',
                          onPressed: () => setModal(() => syncMail('identity')),
                        ),
                      if (hasDomain)
                        Chip(
                          label: s.domainAlias,
                          selected: mailMode == 'domain',
                          onPressed: () => setModal(() => syncMail('domain')),
                        ),
                      Chip(
                        label: s.newTempEmail,
                        selected: mailMode == 'temp_new',
                        onPressed: () => setModal(() => mailMode = 'temp_new'),
                      ),
                      if (st.currentTempMail != null)
                        Chip(
                          label: s.currentTempEmail,
                          selected: mailMode == 'temp_cur',
                          onPressed: () => setModal(() => syncMail('temp_cur')),
                        ),
                      Chip(
                        label: s.manualInput,
                        selected: mailMode == 'custom',
                        onPressed: () => setModal(() => syncMail('custom')),
                      ),
                    ],
                  ),
                  if (mailMode != 'temp_new')
                    TextField(
                      controller: mailCtrl,
                      decoration: InputDecoration(hintText: s.fieldEmail),
                    ),
                  TextField(
                    controller: passCtrl,
                    decoration: InputDecoration(hintText: s.passwordHint),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    svcCtrl.dispose();
    urlCtrl.dispose();
    mailCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _showDomainDialog(
    IdentityStrings s,
    String currentDomain,
  ) async {
    final ctrl = TextEditingController(text: currentDomain);
    await dialogs.showCommonDialog<void>(
      context: context,
      child: AlertDialog(
        title: s.customDomain,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref
                  .read(identityHubProvider.notifier)
                  .setEmailDomain(ctrl.text);
            },
            child: Text(s.save),
          ),
        ],
        child: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: s.domainHint),
        ),
      ),
    );
    ctrl.dispose();
  }

  Widget _buildHeroSection(
    BuildContext context,
    IdentityStrings s,
    IdentityHubState st,
  ) {
    final notifier = ref.read(identityHubProvider.notifier);
    final active = st.activeRecord;
    final cs = context.colorScheme;
    final titleStyle = AppTextStyle.title3.of(context, emphasized: true);
    final subStyle = AppTextStyle.footnote
        .of(context)
        .copyWith(color: cs.onSurfaceVariant);
    final monoStyle = AppTextStyle.subheadline
        .of(context, emphasized: true)
        .copyWith(
          fontFamily: 'JetBrainsMono',
          fontFamilyFallback: const ['DengXian', 'Microsoft YaHei', 'PingFang SC'],
        );

    final purityText = switch (active?.purity) {
      'RESIDENTIAL' => s.residentialClean,
      'DATACENTER' => s.datacenter,
      'PROXY_FLAGGED' => s.proxyFlagged,
      _ => active?.purity ?? '',
    };

    return generateSection(
      items: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              Row(
                spacing: 14,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: active != null && active.countryCode.length == 2
                        ? CircleFlag(active.countryCode.toLowerCase(), size: 48)
                        : DecoratedBox(
                            decoration: ShapeDecoration(
                              color: cs.primaryContainer,
                              shape: AppShape.full,
                            ),
                            child: Center(
                              child: GlyphIcon(
                                AppGlyphs.identity,
                                size: 24,
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          active?.displayNameForLang(s.lang) ?? s.waitingExit,
                          style: titleStyle,
                        ),
                        Text(
                          active != null
                              ? '${active.countryCode}/${active.city} · ${active.timezone} · ${active.exitIp}'
                              : s.waitingExitHint,
                          style: subStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (active != null)
                    TonalChip(
                      label: purityText,
                      color: active.purity == 'RESIDENTIAL'
                          ? cs.successContainer
                          : cs.warningContainer,
                      foregroundColor: active.purity == 'RESIDENTIAL'
                          ? cs.onSuccessContainer
                          : cs.onWarningContainer,
                    ),
                ],
              ),
              if (active != null)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    TonalChip(
                      label: s.tzChip(active.timezone),
                      color: cs.surfaceContainerHighest,
                      foregroundColor: cs.onSurfaceVariant,
                    ),
                    TonalChip(
                      label: s.localeChip(active.locale),
                      color: cs.surfaceContainerHighest,
                      foregroundColor: cs.onSurfaceVariant,
                    ),
                    TonalChip(
                      label: s.webrtcChip(active.exitIp),
                      color: cs.surfaceContainerHighest,
                      foregroundColor: cs.onSurfaceVariant,
                    ),
                    TonalChip(
                      label: active.addressSource == 'osm'
                          ? s.osmVerified
                          : s.registryVerified,
                      color: cs.successContainer,
                      foregroundColor: cs.onSuccessContainer,
                    ),
                    TonalChip(
                      label: s.isolatedCore,
                      color: cs.primaryContainer,
                      foregroundColor: cs.onPrimaryContainer,
                    ),
                  ],
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: st.browserBusy
                        ? null
                        : () => notifier.launchIsolatedBrowser(),
                    child: Text(st.browserBusy ? s.launching : s.launchBrowser),
                  ),
                  OutlinedButton(
                    onPressed: st.browserBusy
                        ? null
                        : () => notifier.launchIsolatedBrowser(
                            url: 'https://www.browserscan.net/',
                          ),
                    child: Text(s.browserScan),
                  ),
                  OutlinedButton(
                    onPressed: st.busy
                        ? null
                        : () => notifier.syncForCurrentExit(forceNew: true),
                    child: Text(st.busy ? s.syncing : s.newIdentity),
                  ),
                  if (active != null)
                    OutlinedButton(
                      onPressed: () => _showEditPersonaDialog(s, active),
                      child: Text(s.editProfile),
                    ),
                  if (active != null)
                    OutlinedButton(
                      onPressed: () {
                        final full = [
                          '${s.fieldName}: ${active.displayNameForLang(s.lang)}',
                          '${s.phoneDobGender}: ${active.phone} / ${active.dob} / ${s.genderLabel(active.gender)}',
                          '${s.fieldEmail}: ${active.email}',
                          '${s.passwordShort}: ${active.password}',
                          '${s.realAddress}: ${active.formattedAddress}',
                          if (active.occupation.isNotEmpty)
                            'Occupation: ${active.occupation}',
                          if (active.nationalId.isNotEmpty)
                            'ID: ${active.nationalId}',
                          'Exit: ${active.exitIp} (${active.countryCode}/${active.city} · ${active.timezone} · ${active.locale})',
                          'GPS: ${active.latitude}, ${active.longitude}',
                        ].join('\n');
                        _copy(s, s.navTitle, full);
                      },
                      child: Text(s.copyAll),
                    ),
                ],
              ),
              if (st.statusMessage.isNotEmpty)
                Text(st.statusMessage, style: subStyle),
            ],
          ),
        ),
        if (active != null) ...[
          ListItem(
            title: Text(
              active.email.isNotEmpty && active.emailSource.isNotEmpty
                  ? '${s.identityEmail} · ${active.emailSource}'
                  : s.identityEmail,
            ),
            subtitle: Text(
              active.email.isNotEmpty ? active.email : s.emailNotSet,
              style: active.email.isNotEmpty ? monoStyle : subStyle,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                TextButton(
                  onPressed: () => _showEmailPickerDialog(s, st),
                  child: Text(
                    active.email.isNotEmpty ? s.switchEmail : s.setEmail,
                  ),
                ),
                if (active.email.isNotEmpty)
                  TextButton(
                    onPressed: () => _copy(s, s.emailShort, active.email),
                    child: Text(s.copy),
                  ),
              ],
            ),
            onTap: active.email.isNotEmpty
                ? () => _copy(s, s.emailShort, active.email)
                : () => _showEmailPickerDialog(s, st),
          ),
          ListItem(
            title: Text(s.realAddress),
            subtitle: Text(active.formattedAddress, style: monoStyle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                if (active.latitude != 0 || active.longitude != 0)
                  TextButton(
                    onPressed: () {
                      final uri = Uri.tryParse(active.openStreetMapUrl);
                      if (uri != null) {
                        unawaited(
                          launchUrl(uri, mode: LaunchMode.externalApplication),
                        );
                      }
                    },
                    child: Text(s.verifyOnMap),
                  ),
                TextButton(
                  onPressed: () =>
                      _copy(s, s.realAddress, active.formattedAddress),
                  child: Text(s.copy),
                ),
              ],
            ),
            onTap: () => _copy(s, s.realAddress, active.formattedAddress),
          ),
          ListItem(
            title: Text(s.phoneDobGender),
            subtitle: Text(
              '${active.phone} · ${active.dob} · ${s.genderLabel(active.gender)}',
              style: monoStyle,
            ),
            trailing: TextButton(
              onPressed: () => _copy(s, s.fieldPhone, active.phone),
              child: Text(s.copy),
            ),
            onTap: () => _copy(s, s.fieldPhone, active.phone),
          ),
          if (active.occupation.isNotEmpty || active.nationalId.isNotEmpty)
            ListItem(
              title: Text(s.occupationAndId),
              subtitle: Text(
                [
                  if (active.occupation.isNotEmpty) active.occupation,
                  if (active.nationalId.isNotEmpty) active.nationalId,
                ].join(' · '),
                style: monoStyle,
              ),
              trailing: TextButton(
                onPressed: () => _copy(
                  s,
                  'ID',
                  active.nationalId.isNotEmpty
                      ? active.nationalId
                      : active.occupation,
                ),
                child: Text(s.copy),
              ),
              onTap: () => _copy(
                s,
                'ID',
                active.nationalId.isNotEmpty
                    ? active.nationalId
                    : active.occupation,
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildSystemEnvSection(
    BuildContext context,
    IdentityStrings s,
    IdentityHubState st,
  ) {
    final notifier = ref.read(identityHubProvider.notifier);
    final active = st.activeRecord;
    final env = st.systemEnv;
    final cs = context.colorScheme;
    final subStyle = AppTextStyle.footnote
        .of(context)
        .copyWith(color: cs.onSurfaceVariant);
    final monoStyle = AppTextStyle.footnote
        .of(context, emphasized: true)
        .copyWith(
          fontFamily: 'JetBrainsMono',
          fontFamilyFallback: const ['DengXian', 'Microsoft YaHei', 'PingFang SC'],
        );

    final targetWinTz = active != null
        ? (resolveWindowsTimezone(active.timezone, active.countryCode) ?? '')
        : '';
    final targetGeoId = active != null
        ? (countryToWindowsGeoId[active.countryCode.toUpperCase()] ?? 244)
        : 0;
    final isTzMatched = env != null &&
        targetWinTz.isNotEmpty &&
        env.windowsTimezone.toLowerCase() == targetWinTz.toLowerCase();
    final isRegionMatched = env != null &&
        active != null &&
        (env.geoId == targetGeoId ||
            env.culture.toLowerCase() == active.locale.toLowerCase());
    final isAligned = isTzMatched && isRegionMatched;

    return generateSection(
      title: s.sysEnvSectionTitle,
      items: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Row(
                spacing: 8,
                children: [
                  TonalChip(
                    label: isAligned ? s.sysEnvSynced : s.sysEnvDefault,
                    color: isAligned
                        ? cs.successContainer
                        : cs.surfaceContainerHighest,
                    foregroundColor: isAligned
                        ? cs.onSuccessContainer
                        : cs.onSurfaceVariant,
                  ),
                  if (active != null && Platform.isWindows)
                    Expanded(
                      child: Text(
                        'Target: $targetWinTz · GeoID $targetGeoId · ${active.locale}',
                        style: monoStyle.copyWith(color: cs.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
              if (!Platform.isWindows)
                Text(s.androidSysNote, style: subStyle),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (Platform.isAndroid) ...[
                    FilledButton(
                      onPressed: () async {
                        final targetHint = active != null
                            ? '${active.timezone} (${active.countryCode})'
                            : 'Timezone';
                        if (active != null) {
                          unawaited(
                            Clipboard.setData(
                              ClipboardData(text: active.timezone),
                            ),
                          );
                        }
                        final ok = await app?.openSystemSettings('date') ?? false;
                        if (ok) {
                          dialogs.showBanner(
                            s.androidSettingsOpened(targetHint),
                            level: BannerLevel.success,
                          );
                        }
                      },
                      child: Text(s.openAndroidDateBtn),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final targetHint = active != null
                            ? '${active.locale} (${active.countryCode})'
                            : 'Locale';
                        final ok =
                            await app?.openSystemSettings('locale') ?? false;
                        if (ok) {
                          dialogs.showBanner(
                            s.androidSettingsOpened(targetHint),
                            level: BannerLevel.success,
                          );
                        }
                      },
                      child: Text(s.openAndroidLangBtn),
                    ),
                  ] else
                    FilledButton(
                      onPressed: (st.sysEnvBusy || active == null)
                          ? null
                          : () async {
                              final res = await notifier.syncSystemEnvironment();
                              dialogs.showBanner(
                                res.message,
                                level: res.success
                                    ? BannerLevel.success
                                    : BannerLevel.warning,
                              );
                            },
                      child: Text(
                        st.sysEnvBusy ? s.syncSystemBusy : s.syncSystemBtn,
                      ),
                    ),
                  if (Platform.isWindows && st.systemEnvBackedUp)
                    OutlinedButton(
                      onPressed: st.sysEnvBusy
                          ? null
                          : () async {
                              final res =
                                  await notifier.restoreSystemEnvironment();
                              dialogs.showBanner(
                                res.message,
                                level: res.success
                                    ? BannerLevel.success
                                    : BannerLevel.warning,
                              );
                            },
                      child: Text(s.restoreSystemBtn),
                    ),
                  if (Platform.isWindows)
                    OutlinedButton(
                      onPressed: st.sysEnvBusy
                          ? null
                          : () => notifier.inspectSystemEnvironment(),
                      child: Text(s.refreshEnvBtn),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (Platform.isWindows && env != null) ...[
          ListItem(
            title: Text(s.sysEnvTzRow),
            subtitle: Text(
              env.windowsTimezone.isNotEmpty ? env.windowsTimezone : '—',
              style: monoStyle,
            ),
            trailing: targetWinTz.isNotEmpty
                ? TonalChip(
                    label: isTzMatched ? 'OK' : targetWinTz,
                    color: isTzMatched
                        ? cs.successContainer
                        : cs.surfaceContainerHighest,
                    foregroundColor: isTzMatched
                        ? cs.onSuccessContainer
                        : cs.onSurfaceVariant,
                  )
                : null,
          ),
          ListItem(
            title: Text(s.sysEnvRegionRow),
            subtitle: Text(
              'GeoID ${env.geoId} · Culture ${env.culture}',
              style: monoStyle,
            ),
          ),
          ListItem(
            title: Text(s.sysEnvLangRow),
            subtitle: Text(
              [
                if (env.languages.isNotEmpty) env.languages.join(', '),
                if (env.envTz.isNotEmpty) 'TZ=${env.envTz}',
                if (env.envLang.isNotEmpty) 'LANG=${env.envLang}',
              ].join(' · '),
              style: monoStyle,
            ),
          ),
          ListItem.toggle(
            title: Text(s.autoSyncSysToggle),
            subtitle: Text(s.autoSyncSysSub),
            value: st.autoSyncSystemEnv,
            onChanged: (v) => notifier.setAutoSyncSystemEnv(v),
          ),
        ],
      ],
    );
  }

  Widget _buildAccountsSection(
    BuildContext context,
    IdentityStrings s,
    IdentityHubState st,
  ) {
    final active = st.activeRecord;
    final notifier = ref.read(identityHubProvider.notifier);
    final cs = context.colorScheme;
    final accounts = active?.accounts ?? const <IdentityAccount>[];

    return generateSection(
      title: s.accountsTitle,
      items: [
        ListItem(
          title: Text(s.addWebsiteAccount),
          trailing: FilledButton(
            onPressed:
                active == null ? null : () => _showAddAccountDialog(s, st),
            child: Text(s.addAccountBtn),
          ),
        ),
        for (final acct in accounts)
          ListItem(
            title: Row(
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    acct.serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TonalChip(
                  label: acct.status == 'active'
                      ? s.statusActive
                      : s.statusPending,
                  color: acct.status == 'active'
                      ? cs.successContainer
                      : cs.surfaceContainerHighest,
                  foregroundColor: acct.status == 'active'
                      ? cs.onSuccessContainer
                      : cs.onSurfaceVariant,
                  onPressed: () => notifier.toggleAccountStatus(acct.id),
                ),
              ],
            ),
            subtitle: Text(
              acct.email,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(
          fontFamily: 'JetBrainsMono',
          fontFamilyFallback: const ['DengXian', 'Microsoft YaHei', 'PingFang SC'],
        ),
            ),
            trailing: Wrap(
              spacing: 4,
              children: [
                TextButton(
                  onPressed: () => _copy(s, s.emailShort, acct.email),
                  child: Text(s.emailShort),
                ),
                TextButton(
                  onPressed: () => _copy(s, s.passwordShort, acct.password),
                  child: Text(s.passwordShort),
                ),
                if (acct.loginUrl.isNotEmpty)
                  TextButton(
                    onPressed: () =>
                        notifier.launchIsolatedBrowser(url: acct.loginUrl),
                    child: Text(s.openIsolated),
                  ),
                TextButton(
                  onPressed: () => notifier.deleteAccount(acct.id),
                  child: Text(s.delete, style: TextStyle(color: cs.error)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTempMailSection(
    BuildContext context,
    IdentityStrings s,
    IdentityHubState st,
  ) {
    final notifier = ref.read(identityHubProvider.notifier);
    final cs = context.colorScheme;
    final cur = st.currentTempMail;
    final monoStyle = AppTextStyle.subheadline
        .of(context, emphasized: true)
        .copyWith(
          fontFamily: 'JetBrainsMono',
          fontFamilyFallback: const ['DengXian', 'Microsoft YaHei', 'PingFang SC'],
        );

    return generateSection(
      title: s.tempMailTitle,
      items: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (id, lbl) in [
                    ('auto', s.smartAuto),
                    ('tempmail_io', 'TempMail.io'),
                    ('maildrop', 'Maildrop.cc'),
                    ('guerrillamail', 'GuerrillaMail'),
                  ])
                    Chip(
                      label: lbl,
                      selected: _selectedTmProvider == id,
                      onPressed: () => setState(() => _selectedTmProvider = id),
                    ),
                ],
              ),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          cur != null
                              ? '${s.tempMailTitle} · ${cur.providerLabel}'
                              : s.noTempMailYet,
                          style: AppTextStyle.footnote
                              .of(context)
                              .copyWith(color: cs.onSurfaceVariant),
                        ),
                        Text(cur?.email ?? s.tempMailPrompt, style: monoStyle),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: st.mailBusy
                        ? null
                        : () async {
                            final box = await notifier.createTempMail(
                              provider: _selectedTmProvider,
                            );
                            if (box != null) {
                              _copy(s, s.tempMailTitle, box.email);
                            }
                          },
                    child: Text(st.mailBusy ? s.processing : s.generateNow),
                  ),
                ],
              ),
              if (cur != null)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => _copy(s, s.tempMailTitle, cur.email),
                      child: Text(s.copyEmail),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        await notifier.updateActivePersona(
                          email: cur.email,
                          emailSource: cur.providerLabel,
                        );
                        dialogs.showBanner(
                          s.emailSetSuccess,
                          level: BannerLevel.success,
                        );
                      },
                      child: Text(s.setAsIdentityEmail),
                    ),
                    OutlinedButton(
                      onPressed: st.mailBusy
                          ? null
                          : () => notifier.fetchTempMessages(),
                      child: Text(s.refreshInbox),
                    ),
                    OutlinedButton(
                      onPressed: () => _toggleAutoPoll(s),
                      child: Text(s.autoPollLabel(_autoPoll)),
                    ),
                    OutlinedButton(
                      onPressed: st.mailBusy
                          ? null
                          : () {
                              if (_autoPoll) _toggleAutoPoll(s);
                              notifier.deleteTempMailbox(cur.email);
                            },
                      child: Text(
                        s.deleteInbox,
                        style: TextStyle(color: cs.error),
                      ),
                    ),
                  ],
                ),
              if (st.tempMailHistory.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${s.savedInboxes} (${st.tempMailHistory.length})',
                      style: AppTextStyle.footnote
                          .of(context)
                          .copyWith(color: cs.onSurfaceVariant),
                    ),
                    if (st.tempMailHistory.length > 1)
                      TextButton(
                        onPressed: () {
                          if (_autoPoll) _toggleAutoPoll(s);
                          notifier.clearAllTempMailboxes();
                        },
                        child: Text(
                          s.clearAllInboxes,
                          style: TextStyle(color: cs.error),
                        ),
                      ),
                  ],
                ),
                Column(
                  spacing: 6,
                  children: [
                    for (final h in st.tempMailHistory.take(8))
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Chip(
                              label: '${h.email} · ${h.providerLabel}',
                              selected: cur?.email == h.email,
                              onPressed: () => notifier.selectTempMailbox(h.email),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (cur?.email == h.email && _autoPoll) {
                                _toggleAutoPoll(s);
                              }
                              notifier.deleteTempMailbox(h.email);
                            },
                            child: Text(
                              s.delete,
                              style: TextStyle(color: cs.error),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        for (final msg in st.tempMessages)
          ListItem(
            title: Text(msg.subject),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  '${msg.from} · ${msg.snippet}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (msg.otpCodes.isNotEmpty || msg.verifyLinks.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final code in msg.otpCodes)
                        TonalChip(
                          label: s.otpChip(code),
                          color: cs.primaryContainer,
                          foregroundColor: cs.onPrimaryContainer,
                          onPressed: () => _copy(s, 'OTP', code),
                        ),
                      for (final link in msg.verifyLinks.take(1))
                        TonalChip(
                          label: s.openVerifyLink,
                          color: cs.successContainer,
                          foregroundColor: cs.onSuccessContainer,
                          onPressed: () =>
                              notifier.launchIsolatedBrowser(url: link),
                        ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSettingsAndHistorySection(
    BuildContext context,
    IdentityStrings s,
    IdentityHubState st,
  ) {
    final notifier = ref.read(identityHubProvider.notifier);
    final cs = context.colorScheme;
    return generateSection(
      title: s.settingsHistoryTitle,
      items: [
        ListItem.toggle(
          title: Text(s.autoAlignExit),
          subtitle: Text(s.autoAlignExitSub),
          value: st.autoSyncOnExitChange,
          onChanged: (v) => notifier.setAutoSync(v),
        ),
        ListItem(
          title: Text(s.customDomain),
          subtitle: Text(
            st.emailDomain.isEmpty ? s.notConfigured : '@${st.emailDomain}',
          ),
          trailing: TextButton(
            onPressed: () => _showDomainDialog(s, st.emailDomain),
            child: Text(st.emailDomain.isEmpty ? s.configure : s.modify),
          ),
          onTap: () => _showDomainDialog(s, st.emailDomain),
        ),
        for (final r in st.records.take(15))
          ListItem(
            title: Text(
              '${r.displayNameForLang(s.lang)} (${r.countryCode}/${r.city})',
            ),
            subtitle: Text(
              r.email.isNotEmpty
                  ? '${r.email} · ${r.exitIp}'
                  : '${r.exitIp} · ${r.timezone}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                if (r.id == st.activeRecord?.id)
                  TonalChip(
                    label: s.currentBadge,
                    color: cs.primaryContainer,
                    foregroundColor: cs.onPrimaryContainer,
                  )
                else
                  TextButton(
                    onPressed: () => notifier.selectIdentity(r.id),
                    child: Text(s.switchBack),
                  ),
                TextButton(
                  onPressed: () => notifier.deleteIdentity(r.id),
                  child: Text(s.delete, style: TextStyle(color: cs.error)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = IdentityStrings.of(context);
    final st = ref.watch(identityHubProvider);
    final notifier = ref.read(identityHubProvider.notifier);
    final sections = [
      _buildHeroSection(context, s, st),
      _buildSystemEnvSection(context, s, st),
      _buildAccountsSection(context, s, st),
      _buildTempMailSection(context, s, st),
      _buildSettingsAndHistorySection(context, s, st),
    ];

    return Scaffold(
      title: s.navTitle,
      isLoading: st.busy || st.browserBusy || st.mailBusy || st.sysEnvBusy,
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: s.refreshTooltip,
          onPressed: () => notifier.syncForCurrentExit(),
        ),
      ],
      body: Builder(
        builder: (context) => SectionsView.builder(
          controller: _controller,
          itemCount: sections.length,
          itemBuilder: (_, index) => sections[index],
          bottom: 24,
        ),
      ),
    );
  }
}
