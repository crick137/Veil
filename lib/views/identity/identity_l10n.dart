import 'package:flutter/widgets.dart';

/// Complete 7-language localization for the Identity & System Environment studio.
/// Automatically tracks [Localizations.localeOf] without requiring app restarts.
class IdentityStrings {
  const IdentityStrings._(this.lang);

  final String lang;

  static IdentityStrings of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    return fromCode(code);
  }

  static IdentityStrings fromCode(String code) {
    final norm = code.split(RegExp(r'[-_]')).first.toLowerCase();
    return switch (norm) {
      'zh' => const IdentityStrings._('zh'),
      'ja' => const IdentityStrings._('ja'),
      'ko' => const IdentityStrings._('ko'),
      'ru' => const IdentityStrings._('ru'),
      'fr' => const IdentityStrings._('fr'),
      'es' => const IdentityStrings._('es'),
      _ => const IdentityStrings._('en'),
    };
  }

  String _t({
    required String zh,
    required String en,
    String? ja,
    String? ko,
    String? ru,
    String? fr,
    String? es,
  }) => switch (lang) {
    'zh' => zh,
    'ja' => ja ?? en,
    'ko' => ko ?? en,
    'ru' => ru ?? en,
    'fr' => fr ?? en,
    'es' => es ?? en,
    _ => en,
  };

  String get navTitle => _t(
    zh: '身份',
    en: 'Identity',
    ja: 'アイデンティティ',
    ko: '신원',
    ru: 'Личность',
    fr: 'Identité',
    es: 'Identidad',
  );

  String get refreshTooltip => _t(
    zh: '按当前代理出口刷新对齐身份',
    en: 'Sync identity with current proxy exit',
    ja: '現在のプロキシ出口に合わせて同期',
    ko: '현재 프록시 출구에 맞춰 신원 동기화',
    ru: 'Синхронизировать с текущим выходом прокси',
    fr: 'Aligner avec la sortie proxy actuelle',
    es: 'Alinear con la salida proxy actual',
  );

  String get waitingExit => _t(
    zh: '等待对齐代理出口',
    en: 'Waiting for proxy exit',
    ja: 'プロキシ出口を待機中',
    ko: '프록시 출구 대기 중',
    ru: 'Ожидание выхода прокси',
    fr: 'En attente de la sortie proxy',
    es: 'Esperando salida del proxy',
  );

  String get waitingExitHint => _t(
    zh: '启动代理或切换节点后自动建立匹配地区的真实身份',
    en: 'Start proxy or switch node to synthesize a matching regional persona',
    ja: 'プロキシを起動またはノード切替で地域一致のアイデンティティを生成',
    ko: '프록시 시작 또는 노드 전환 시 지역 일치 신원을 자동 생성합니다',
    ru: 'Запустите прокси или смените узел для создания локальной личности',
    fr: 'Démarrez le proxy pour générer un profil régional authentique',
    es: 'Inicie el proxy para generar una identidad regional auténtica',
  );

  String get residentialClean => _t(
    zh: '住宅 · 优',
    en: 'Residential',
    ja: '住宅IP · 良',
    ko: '주거용 · 양호',
    ru: 'Резидентный',
    fr: 'Résidentiel',
    es: 'Residencial',
  );

  String get datacenter => _t(
    zh: '机房 IP',
    en: 'Datacenter',
    ja: 'データセンター',
    ko: '데이터센터',
    ru: 'Дата-центр',
    fr: 'Datacenter',
    es: 'Centro de datos',
  );

  String get proxyFlagged => _t(
    zh: '代理标记',
    en: 'Proxy Flagged',
    ja: 'プロキシ検知',
    ko: '프록시 감지',
    ru: 'Флаг прокси',
    fr: 'Proxy détecté',
    es: 'Proxy marcado',
  );

  String tzChip(String tz) => _t(
    zh: '时区 $tz',
    en: 'TZ $tz',
    ja: 'TZ $tz',
    ko: '시간대 $tz',
    ru: 'Пояс $tz',
    fr: 'Fuseau $tz',
    es: 'Zona $tz',
  );

  String localeChip(String loc) => _t(
    zh: '语言 $loc',
    en: 'Locale $loc',
    ja: '言語 $loc',
    ko: '언어 $loc',
    ru: 'Локаль $loc',
    fr: 'Langue $loc',
    es: 'Idioma $loc',
  );

  String webrtcChip(String ip) => _t(
    zh: 'WebRTC 锁定 $ip',
    en: 'WebRTC $ip',
    ja: 'WebRTC固定 $ip',
    ko: 'WebRTC 고정 $ip',
    ru: 'WebRTC $ip',
    fr: 'WebRTC $ip',
    es: 'WebRTC $ip',
  );

  String get osmVerified => _t(
    zh: 'OSM 实景门牌',
    en: 'OSM Premise',
    ja: 'OSM 実在住所',
    ko: 'OSM 실주소',
    ru: 'OSM адрес',
    fr: 'Adresse OSM',
    es: 'Dirección OSM',
  );

  String get registryVerified => _t(
    zh: '实景地址库',
    en: 'Verified Address',
    ja: '実在住所データ',
    ko: '실제 주소 DB',
    ru: 'База адресов',
    fr: 'Adresse vérifiée',
    es: 'Dirección verificada',
  );

  String get isolatedCore => _t(
    zh: 'C++ 反检测隔离',
    en: 'C++ Anti-Detect',
    ja: 'C++ 隔離ブラウザ',
    ko: 'C++ 안티디텍트',
    ru: 'C++ Изоляция',
    fr: 'C++ Anti-Détection',
    es: 'C++ Antidetección',
  );

  String get launchBrowser => _t(
    zh: '打开隔离浏览器',
    en: 'Launch Isolated Browser',
    ja: '隔離ブラウザを起動',
    ko: '격리 브라우저 열기',
    ru: 'Изолированный браузер',
    fr: 'Navigateur isolé',
    es: 'Navegador aislado',
  );

  String get launching => _t(
    zh: '启动中...',
    en: 'Launching...',
    ja: '起動中...',
    ko: '실행 중...',
    ru: 'Запуск...',
    fr: 'Lancement...',
    es: 'Iniciando...',
  );

  String get browserScan => _t(
    zh: 'BrowserScan 体检',
    en: 'BrowserScan Audit',
    ja: 'BrowserScan 診断',
    ko: 'BrowserScan 점검',
    ru: 'Проверка BrowserScan',
    fr: 'Audit BrowserScan',
    es: 'Prueba BrowserScan',
  );

  String get newIdentity => _t(
    zh: '换新身份',
    en: 'New Identity',
    ja: '新規生成',
    ko: '새 신원 생성',
    ru: 'Новая личность',
    fr: 'Nouveau profil',
    es: 'Nueva identidad',
  );

  String get syncing => _t(
    zh: '对齐中...',
    en: 'Syncing...',
    ja: '同期中...',
    ko: '동기화 중...',
    ru: 'Синхронизация...',
    fr: 'Synchronisation...',
    es: 'Sincronizando...',
  );

  String get editProfile => _t(
    zh: '自定义资料',
    en: 'Edit Profile',
    ja: '編集',
    ko: '정보 수정',
    ru: 'Редактировать',
    fr: 'Modifier',
    es: 'Editar',
  );

  String get copyAll => _t(
    zh: '复制整套',
    en: 'Copy All',
    ja: '一括コピー',
    ko: '전체 복사',
    ru: 'Копировать всё',
    fr: 'Tout copier',
    es: 'Copiar todo',
  );

  String get verifyOnMap => _t(
    zh: '地图核验',
    en: 'Map',
    ja: '地図確認',
    ko: '지도 확인',
    ru: 'Карта',
    fr: 'Carte',
    es: 'Mapa',
  );

  String get copy => _t(
    zh: '复制',
    en: 'Copy',
    ja: 'コピー',
    ko: '복사',
    ru: 'Копир.',
    fr: 'Copier',
    es: 'Copiar',
  );

  String get identityEmail => _t(
    zh: '身份邮箱',
    en: 'Identity Email',
    ja: 'メール',
    ko: '신원 이메일',
    ru: 'Почта личности',
    fr: 'E-mail du profil',
    es: 'Correo de identidad',
  );

  String get emailNotSet => _t(
    zh: '未设置（点击右侧选择或生成）',
    en: 'Not set (select or generate on the right)',
    ja: '未設定（右側から選択または生成）',
    ko: '미설정 (오른쪽에서 선택 또는 생성)',
    ru: 'Не задано (выберите или создайте справа)',
    fr: 'Non défini (choisir ou générer à droite)',
    es: 'Sin configurar (elija o genere a la derecha)',
  );

  String get switchEmail => _t(
    zh: '切换邮箱',
    en: 'Change',
    ja: '変更',
    ko: '변경',
    ru: 'Сменить',
    fr: 'Changer',
    es: 'Cambiar',
  );

  String get setEmail => _t(
    zh: '设置邮箱',
    en: 'Set Email',
    ja: '設定',
    ko: '설정',
    ru: 'Задать',
    fr: 'Définir',
    es: 'Configurar',
  );

  String get realAddress => _t(
    zh: '真实地址与邮编',
    en: 'Real Address & Postal Code',
    ja: '実在住所・郵便番号',
    ko: '실제 주소 및 우편번호',
    ru: 'Реальный адрес и индекс',
    fr: 'Adresse réelle & code postal',
    es: 'Dirección real y código postal',
  );

  String get phoneDobGender => _t(
    zh: '当地电话 / 生日 / 性别',
    en: 'Local Phone / DOB / Gender',
    ja: '電話番号・生年月日・性別',
    ko: '현지 전화 / 생년월일 / 성별',
    ru: 'Телефон / Дата рождения / Пол',
    fr: 'Téléphone / Naissance / Genre',
    es: 'Teléfono / Nacimiento / Género',
  );

  String get occupationAndId => _t(
    zh: '职业 / 本地格式证件号（测试校验位）',
    en: 'Occupation / Format-Valid ID (Synthetic)',
    ja: '職業・テスト用ID（形式整合）',
    ko: '직업 / 현지 형식 ID (테스트)',
    ru: 'Профессия / Тестовый ID',
    fr: 'Profession / ID format local (test)',
    es: 'Ocupación / ID formato local (prueba)',
  );

  String genderLabel(String g) => g == 'Female'
      ? _t(zh: '女', en: 'Female', ja: '女性', ko: '여성', ru: 'Жен', fr: 'F', es: 'F')
      : _t(zh: '男', en: 'Male', ja: '男性', ko: '남성', ru: 'Муж', fr: 'M', es: 'M');

  // --- System Environment Sync Section ---
  String get sysEnvSectionTitle => _t(
    zh: '系统环境一键模拟',
    en: 'System Environment Alignment',
    ja: 'システム環境の一括同期',
    ko: '시스템 환경 원클릭 동기화',
    ru: 'Синхронизация среды ОС',
    fr: 'Alignement système',
    es: 'Sincronización del sistema',
  );

  String get sysEnvSynced => _t(
    zh: '系统环境已对齐',
    en: 'System Aligned',
    ja: 'システム同期済',
    ko: '시스템 동기화됨',
    ru: 'ОС синхронизирована',
    fr: 'Système aligné',
    es: 'Sistema alineado',
  );

  String get sysEnvDefault => _t(
    zh: '本机原始环境',
    en: 'Host Default',
    ja: '元の環境',
    ko: '기본 시스템 환경',
    ru: 'Исходная ОС',
    fr: 'Environnement hôte',
    es: 'Entorno original',
  );

  String get syncSystemBtn => _t(
    zh: '一键同步整个系统环境',
    en: 'Sync Entire System Env',
    ja: 'システム環境を一括変更',
    ko: '시스템 환경 원클릭 변경',
    ru: 'Синхронизировать всю ОС',
    fr: 'Synchroniser le système',
    es: 'Sincronizar todo el sistema',
  );

  String get syncSystemBusy => _t(
    zh: '正在同步系统环境...',
    en: 'Syncing System...',
    ja: 'システム同期中...',
    ko: '시스템 동기화 중...',
    ru: 'Применение...',
    fr: 'Application...',
    es: 'Aplicando...',
  );

  String get restoreSystemBtn => _t(
    zh: '一键还原原始环境',
    en: 'Restore Original Env',
    ja: '元の環境に戻す',
    ko: '원래 환경 복원',
    ru: 'Восстановить ОС',
    fr: 'Restaurer l\'origine',
    es: 'Restaurar original',
  );

  String get refreshEnvBtn => _t(
    zh: '检测本机环境',
    en: 'Inspect Host',
    ja: '環境を検出',
    ko: '환경 점검',
    ru: 'Проверить ОС',
    fr: 'Inspecter',
    es: 'Inspeccionar',
  );

  String get sysEnvTzRow => _t(
    zh: '系统时区 (OS Timezone)',
    en: 'OS Timezone',
    ja: 'OS タイムゾーン',
    ko: 'OS 시간대',
    ru: 'Часовой пояс ОС',
    fr: 'Fuseau horaire OS',
    es: 'Zona horaria del SO',
  );

  String get sysEnvRegionRow => _t(
    zh: '系统地区与格式 (GeoID / Culture)',
    en: 'OS Region & Format (GeoID / Culture)',
    ja: 'OS 地域・書式 (GeoID / Culture)',
    ko: 'OS 지역 및 서식 (GeoID / Culture)',
    ru: 'Регион и формат ОС',
    fr: 'Région & format OS',
    es: 'Región y formato del SO',
  );

  String get sysEnvLangRow => _t(
    zh: '系统首选语言与环境变量 (保留输入法)',
    en: 'Preferred Language & TZ/LANG (Keeps IME)',
    ja: '優先言語・環境変数 (IME保持)',
    ko: '기본 언어 및 환경 변수 (입력기 유지)',
    ru: 'Язык системы и TZ/LANG',
    fr: 'Langue système & TZ/LANG',
    es: 'Idioma del sistema y TZ/LANG',
  );

  String get autoSyncSysToggle => _t(
    zh: '切换身份时自动同步系统环境',
    en: 'Auto-sync OS environment when identity changes',
    ja: 'アイデンティティ変更時にOS環境も自動同期',
    ko: '신원 변경 시 시스템 환경 자동 동기화',
    ru: 'Автосинхронизация ОС при смене личности',
    fr: 'Auto-aligner le système au changement de profil',
    es: 'Sincronizar SO automáticamente al cambiar identidad',
  );

  String get autoSyncSysSub => _t(
    zh: '自动切换 Windows 时区、地区 GeoID、区域格式、首选语言并刷新 DNS 缓存（随时可一键还原）',
    en: 'Aligns Windows timezone, GeoID, culture, primary language & flushes DNS (1-click reversible)',
    ja: 'Windowsのタイムゾーン・地域・言語を自動切替しDNSキャッシュを更新（ワンクリック復元可）',
    ko: 'Windows 시간대·지역·언어 자동 일치 및 DNS 초기화 (원클릭 복원 지원)',
    ru: 'Меняет часовой пояс, регион, локаль Windows и очищает DNS (откат в 1 клик)',
    fr: 'Aligne fuseau, région, langue Windows et vide le cache DNS (réversible en 1 clic)',
    es: 'Alinea zona horaria, región, idioma de Windows y limpia DNS (reversible en 1 clic)',
  );

  String get androidSysNote => _t(
    zh: '免 Root Android 不允许后台静默改系统时钟；点下方按钮可一键直达系统日期/时区与语言设置。',
    en: 'Non-root Android restricts silent OS clock changes; tap below to jump directly to Date & Time or Language settings.',
    ja: '非Root Androidは自動時刻変更不可。下のボタンから日付・言語設定へ直接移動できます。',
    ko: '비루팅 Android는 시스템 시계 자동 변경이 제한됩니다. 아래 버튼으로 날짜·언어 설정으로 바로 이동하세요.',
    ru: 'Android без Root запрещает тихую смену времени; кнопки ниже сразу открывают системные настройки.',
    fr: 'Android sans root bloque la modification silencieuse ; ouvrez directement Date/Heure ou Langue ci-dessous.',
    es: 'Android sin root bloquea cambios silenciosos; abra directamente Fecha/Hora o Idioma abajo.',
  );

  String get openAndroidDateBtn => _t(
    zh: '直达系统日期与时区',
    en: 'Open Date & Time Settings',
    ja: '日付と時刻の設定を開く',
    ko: '날짜 및 시간 설정 열기',
    ru: 'Открыть дату и время',
    fr: 'Ouvrir Date et heure',
    es: 'Abrir Fecha y hora',
  );

  String get openAndroidLangBtn => _t(
    zh: '直达系统语言设置',
    en: 'Open Language Settings',
    ja: '言語設定を開く',
    ko: '언어 설정 열기',
    ru: 'Открыть язык системы',
    fr: 'Ouvrir Langue',
    es: 'Abrir Idioma',
  );

  String androidSettingsOpened(String target) => _t(
    zh: '已打开系统设置 · 目标参考：$target',
    en: 'Opened system settings · Target: $target',
    ja: 'システム設定を開きました · 目標: $target',
    ko: '시스템 설정을 열었습니다 · 목표: $target',
    ru: 'Настройки открыты · Цель: $target',
    fr: 'Paramètres ouverts · Cible : $target',
    es: 'Ajustes abiertos · Objetivo: $target',
  );

  // --- Accounts ---
  String get accountsTitle => _t(
    zh: '账号',
    en: 'Accounts',
    ja: 'アカウント',
    ko: '계정',
    ru: 'Аккаунты',
    fr: 'Comptes',
    es: 'Cuentas',
  );

  String get addWebsiteAccount => _t(
    zh: '添加网站账号',
    en: 'Add Website Account',
    ja: 'サイトアカウントを追加',
    ko: '웹사이트 계정 추가',
    ru: 'Добавить аккаунт сайта',
    fr: 'Ajouter un compte',
    es: 'Añadir cuenta web',
  );

  String get addAccountBtn => _t(
    zh: '+ 添加账号',
    en: '+ Add Account',
    ja: '+ 追加',
    ko: '+ 계정 추가',
    ru: '+ Добавить',
    fr: '+ Ajouter',
    es: '+ Añadir',
  );

  String get statusActive => _t(
    zh: '已注册',
    en: 'Active',
    ja: '登録済',
    ko: '가입됨',
    ru: 'Активен',
    fr: 'Actif',
    es: 'Activo',
  );

  String get statusPending => _t(
    zh: '未注册',
    en: 'Pending',
    ja: '未登録',
    ko: '대기',
    ru: 'Ожидает',
    fr: 'En attente',
    es: 'Pendiente',
  );

  String get emailShort => _t(zh: '邮箱', en: 'Email', ja: 'メール', ko: '이메일', ru: 'Почта', fr: 'E-mail', es: 'Correo');
  String get passwordShort => _t(zh: '密码', en: 'Pass', ja: 'パスワード', ko: '비밀번호', ru: 'Пароль', fr: 'Mot de passe', es: 'Clave');
  String get openIsolated => _t(zh: '隔离打开', en: 'Open Isolated', ja: '隔離起動', ko: '격리 열기', ru: 'Открыть', fr: 'Isolé', es: 'Aislado');
  String get delete => _t(zh: '删除', en: 'Delete', ja: '削除', ko: '삭제', ru: 'Удалить', fr: 'Suppr.', es: 'Eliminar');
  String get cancel => _t(zh: '取消', en: 'Cancel', ja: 'キャンセル', ko: '취소', ru: 'Отмена', fr: 'Annuler', es: 'Cancelar');
  String get apply => _t(zh: '应用', en: 'Apply', ja: '適用', ko: '적용', ru: 'Применить', fr: 'Appliquer', es: 'Aplicar');
  String get save => _t(zh: '保存', en: 'Save', ja: '保存', ko: '저장', ru: 'Сохранить', fr: 'Enregistrer', es: 'Guardar');

  // --- Temp Mail ---
  String get tempMailTitle => _t(
    zh: '一次性邮箱',
    en: 'Disposable Inbox',
    ja: '使い捨てメール',
    ko: '일회용 이메일',
    ru: 'Временная почта',
    fr: 'Boîte jetable',
    es: 'Correo temporal',
  );

  String get smartAuto => _t(zh: '智能优选', en: 'Auto', ja: '自動選択', ko: '자동 선택', ru: 'Авто', fr: 'Auto', es: 'Auto');
  String get noTempMailYet => _t(zh: '尚未生成临时邮箱', en: 'No disposable inbox yet', ja: '未作成', ko: '생성된 임시 메일 없음', ru: 'Ящик не создан', fr: 'Aucune boîte créée', es: 'Sin buzón temporal');
  String get tempMailPrompt => _t(zh: '点击右侧按钮生成临时收件地址', en: 'Click generate to create an instant inbox', ja: '右のボタンで即時アドレスを生成', ko: '오른쪽 버튼을 눌러 임시 메일을 생성하세요', ru: 'Нажмите справа для создания ящика', fr: 'Cliquez pour créer une boîte', es: 'Haga clic para crear un buzón');
  String get generateNow => _t(zh: '一键生成', en: 'Generate', ja: '即時生成', ko: '즉시 생성', ru: 'Создать', fr: 'Générer', es: 'Generar');
  String get processing => _t(zh: '处理中...', en: 'Working...', ja: '処理中...', ko: '처리 중...', ru: 'Обработка...', fr: 'En cours...', es: 'Procesando...');
  String get copyEmail => _t(zh: '复制邮箱', en: 'Copy Email', ja: 'メールコピー', ko: '이메일 복사', ru: 'Копировать', fr: 'Copier', es: 'Copiar');
  String get setAsIdentityEmail => _t(zh: '设为身份邮箱', en: 'Use for Identity', ja: '身元メールに設定', ko: '신원 메일로 설정', ru: 'Сделать основным', fr: 'Utiliser', es: 'Usar en perfil');
  String get refreshInbox => _t(zh: '刷新收件', en: 'Refresh', ja: '受信更新', ko: '새로고침', ru: 'Обновить', fr: 'Actualiser', es: 'Actualizar');
  String get deleteInbox => _t(zh: '删除邮箱', en: 'Delete Inbox', ja: 'メール削除', ko: '메일 삭제', ru: 'Удалить ящик', fr: 'Supprimer', es: 'Eliminar buzón');
  String get clearAllInboxes => _t(zh: '清空旧邮箱', en: 'Clear All', ja: 'すべて削除', ko: '모두 삭제', ru: 'Очистить все', fr: 'Tout effacer', es: 'Borrar todos');
  String get savedInboxes => _t(zh: '已保存的临时邮箱', en: 'Saved Disposable Inboxes', ja: '保存済み一時メール', ko: '저장된 임시 메일', ru: 'Сохранённые ящики', fr: 'Boîtes enregistrées', es: 'Buzones guardados');
  String autoPollLabel(bool on) => on
      ? _t(zh: '自动刷码: 开', en: 'Auto-OTP: ON', ja: '自動受信: ON', ko: '자동수신: 켬', ru: 'Авто-OTP: ВКЛ', fr: 'Auto-OTP: ON', es: 'Auto-OTP: SÍ')
      : _t(zh: '自动刷码: 关', en: 'Auto-OTP: OFF', ja: '自動受信: OFF', ko: '자동수신: 끔', ru: 'Авто-OTP: ВЫКЛ', fr: 'Auto-OTP: OFF', es: 'Auto-OTP: NO');

  String otpChip(String code) => _t(
    zh: '验证码 $code (点复制)',
    en: 'OTP $code (Copy)',
    ja: '認証コード $code',
    ko: '인증코드 $code',
    ru: 'Код $code',
    fr: 'Code $code',
    es: 'Código $code',
  );

  String get openVerifyLink => _t(
    zh: '隔离打开验证链接',
    en: 'Open Verify Link Isolated',
    ja: '認証リンクを隔離起動',
    ko: '인증 링크 격리 열기',
    ru: 'Открыть ссылку изолированно',
    fr: 'Ouvrir lien isolé',
    es: 'Abrir enlace aislado',
  );

  // --- Settings & History ---
  String get settingsHistoryTitle => _t(
    zh: '设置与历史',
    en: 'Settings & Vault',
    ja: '設定と履歴',
    ko: '설정 및 기록',
    ru: 'Настройки и архив',
    fr: 'Paramètres & Historique',
    es: 'Ajustes e Historial',
  );

  String get autoAlignExit => _t(
    zh: '出口变化时自动对齐身份',
    en: 'Auto-align identity on exit IP change',
    ja: '出口IP変更時にアイデンティティを自動同期',
    ko: '출구 IP 변경 시 신원 자동 동기화',
    ru: 'Автосинхронизация при смене выходного IP',
    fr: 'Aligner le profil au changement d\'IP',
    es: 'Alinear identidad al cambiar IP de salida',
  );

  String get autoAlignExitSub => _t(
    zh: '切换节点后自动匹配对应国家/城市实景地址、姓名、电话与时区',
    en: 'Matches real local address, native name, phone format, and timezone on node switch',
    ja: 'ノード切替時に実在住所・現地名・電話番号・タイムゾーンを自動一致',
    ko: '노드 전환 시 실제 현지 주소·이름·전화번호·시간대를 자동 일치시킵니다',
    ru: 'Подбирает реальный адрес, имя, телефон и часовой пояс под узел',
    fr: 'Adapte adresse réelle, nom local, téléphone et fuseau au nœud',
    es: 'Ajusta dirección real, nombre local, teléfono y zona horaria al nodo',
  );

  String get customDomain => _t(
    zh: '自定义转发域名',
    en: 'Custom Catch-All Domain',
    ja: '独自転送ドメイン',
    ko: '사용자 지정 도메인',
    ru: 'Свой домен пересылки',
    fr: 'Domaine personnalisé',
    es: 'Dominio personalizado',
  );

  String get notConfigured => _t(zh: '未配置', en: 'Not configured', ja: '未設定', ko: '미설정', ru: 'Не настроен', fr: 'Non configuré', es: 'Sin configurar');
  String get configure => _t(zh: '配置', en: 'Configure', ja: '設定', ko: '설정', ru: 'Настроить', fr: 'Configurer', es: 'Configurar');
  String get modify => _t(zh: '修改', en: 'Edit', ja: '変更', ko: '수정', ru: 'Изменить', fr: 'Modifier', es: 'Editar');
  String get currentBadge => _t(zh: '当前', en: 'Active', ja: '現在', ko: '현재', ru: 'Текущий', fr: 'Actif', es: 'Actual');
  String get switchBack => _t(zh: '切回', en: 'Use', ja: '切替', ko: '전환', ru: 'Выбрать', fr: 'Activer', es: 'Usar');

  // --- Dialogs & Banners ---
  String copiedBanner(String label, String val) => _t(
    zh: '已复制 $label: $val',
    en: 'Copied $label: $val',
    ja: '$label をコピー: $val',
    ko: '$label 복사됨: $val',
    ru: 'Скопировано $label: $val',
    fr: 'Copié $label : $val',
    es: 'Copiado $label: $val',
  );

  String get autoPollStarted => _t(
    zh: '已开启每 5 秒自动查收一次性邮箱验证码',
    en: 'Auto-checking disposable inbox every 5s',
    ja: '5秒ごとに認証コードを自動確認します',
    ko: '5초마다 일회용 메일 인증코드를 자동 확인합니다',
    ru: 'Автопроверка почты каждые 5 сек',
    fr: 'Vérification auto toutes les 5s',
    es: 'Comprobando buzón cada 5s',
  );

  String get pickEmailTitle => _t(zh: '选择当前身份邮箱', en: 'Select Identity Email', ja: 'メールを選択', ko: '신원 이메일 선택', ru: 'Выбор почты', fr: 'Choisir l\'e-mail', es: 'Elegir correo');
  String get createTempOption => _t(zh: '一键生成一次性邮箱', en: 'Generate Disposable Inbox', ja: '使い捨てメールを生成', ko: '새 일회용 메일 생성', ru: 'Создать временную почту', fr: 'Générer une boîte jetable', es: 'Generar correo temporal');
  String get useCurrentTemp => _t(zh: '用当前临时邮箱', en: 'Use Current Disposable', ja: '現在の使い捨てメール', ko: '현재 임시 메일 사용', ru: 'Текущий временный ящик', fr: 'Boîte jetable actuelle', es: 'Usar correo temporal actual');
  String get manualEmail => _t(zh: '手动输入任意邮箱', en: 'Enter Custom Email', ja: '手動入力', ko: '직접 입력', ru: 'Ввести вручную', fr: 'Saisie manuelle', es: 'Correo manual');
  String get manualEmailHint => _t(zh: '输入完整邮箱 (如 name@example.com)', en: 'Full email (e.g. name@example.com)', ja: 'メールアドレスを入力', ko: '이메일 주소 입력', ru: 'Введите полный email', fr: 'Adresse e-mail complète', es: 'Correo electrónico completo');

  String get editProfileTitle => _t(zh: '自定义当前身份资料', en: 'Edit Active Persona', ja: 'プロフィールを編集', ko: '신원 정보 수정', ru: 'Изменить профиль', fr: 'Modifier le profil', es: 'Editar perfil');
  String get fieldName => _t(zh: '姓名', en: 'Full Name', ja: '氏名', ko: '성명', ru: 'Имя', fr: 'Nom complet', es: 'Nombre completo');
  String get fieldEmail => _t(zh: '邮箱地址', en: 'Email', ja: 'メール', ko: '이메일', ru: 'Email', fr: 'E-mail', es: 'Correo');
  String get fieldPhone => _t(zh: '电话号码', en: 'Phone', ja: '電話番号', ko: '전화번호', ru: 'Телефон', fr: 'Téléphone', es: 'Teléfono');
  String get fieldDob => _t(zh: '生日 YYYY-MM-DD', en: 'DOB YYYY-MM-DD', ja: '生年月日 YYYY-MM-DD', ko: '생년월일 YYYY-MM-DD', ru: 'Дата ГГГГ-ММ-ДД', fr: 'Naissance AAAA-MM-JJ', es: 'Nacimiento AAAA-MM-DD');
  String get fieldStreet => _t(zh: '街道地址', en: 'Street Address', ja: '住所', ko: '도로명 주소', ru: 'Улица и дом', fr: 'Adresse', es: 'Dirección');
  String get fieldZip => _t(zh: '邮编', en: 'Postal Code', ja: '郵便番号', ko: '우편번호', ru: 'Индекс', fr: 'Code postal', es: 'Código postal');

  String get serviceNameHint => _t(zh: '网站 / 服务名', en: 'Website / Service', ja: 'サイト / サービス名', ko: '웹사이트 / 서비스명', ru: 'Сайт / сервис', fr: 'Site / Service', es: 'Sitio / Servicio');
  String get urlHint => _t(zh: '网址（可选）', en: 'Login URL (optional)', ja: 'URL（任意）', ko: 'URL (선택)', ru: 'URL входа (необяз.)', fr: 'URL (optionnel)', es: 'URL (opcional)');
  String get passwordHint => _t(zh: '密码（留空自动生成）', en: 'Password (blank = auto-generate)', ja: 'パスワード（空欄で自動生成）', ko: '비밀번호 (비우면 자동 생성)', ru: 'Пароль (пусто = авто)', fr: 'Mot de passe (vide = auto)', es: 'Contraseña (vacío = auto)');
  String get domainHint => _t(zh: '留空不使用（如 example.com）', en: 'Leave blank to disable (e.g. example.com)', ja: '空欄で無効（例: example.com）', ko: '비우면 비활성화 (예: example.com)', ru: 'Пусто — отключить (example.com)', fr: 'Vide pour désactiver', es: 'Vacío para desactivar');
  String get saveAccount => _t(zh: '保存账号', en: 'Save Account', ja: '保存', ko: '계정 저장', ru: 'Сохранить', fr: 'Enregistrer', es: 'Guardar');
  String get emailSetSuccess => _t(zh: '已设为当前身份邮箱', en: 'Set as active identity email', ja: '身元メールに設定しました', ko: '현재 신원 이메일로 설정됨', ru: 'Установлено как основная почта', fr: 'Défini pour le profil', es: 'Establecido para el perfil');

  String get useIdentityEmail => _t(zh: '当前身份邮箱', en: 'Identity Email', ja: '身元メール', ko: '신원 이메일', ru: 'Почта профиля', fr: 'E-mail profil', es: 'Correo del perfil');
  String get domainAlias => _t(zh: '域名别名', en: 'Domain Alias', ja: 'ドメイン別名', ko: '도메인 별칭', ru: 'Алиас домена', fr: 'Alias domaine', es: 'Alias dominio');
  String get newTempEmail => _t(zh: '新建一次性邮箱', en: 'New Disposable', ja: '新規使い捨て', ko: '새 임시 메일', ru: 'Новый временный', fr: 'Nouvelle jetable', es: 'Nuevo temporal');
  String get currentTempEmail => _t(zh: '当前临时邮箱', en: 'Current Disposable', ja: '現在の臨時メール', ko: '현재 임시 메일', ru: 'Текущий временный', fr: 'Jetable actuelle', es: 'Temporal actual');
  String get manualInput => _t(zh: '手动填写', en: 'Manual', ja: '手動', ko: '직접 입력', ru: 'Вручную', fr: 'Manuel', es: 'Manual');
}
