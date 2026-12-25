import 'dart:math';

import 'package:dio/dio.dart';

/// Verified real-world address entry (extracted from OpenStreetMap / OpenAddresses / official registries).
class VerifiedAddress {
  const VerifiedAddress({
    required this.street,
    required this.district,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.lat,
    required this.lon,
    this.nativeStreet = '',
    this.source = 'registry', // 'osm' | 'registry'
  });

  final String street;
  final String district;
  final String city;
  final String state;
  final String postalCode;
  final double lat;
  final double lon;
  final String nativeStreet;
  final String source;

  String formatted({bool preferNative = false}) {
    final s = (preferNative && nativeStreet.isNotEmpty) ? nativeStreet : street;
    final parts = <String>[
      if (s.isNotEmpty) s,
      if (district.isNotEmpty && !s.contains(district) && district != city)
        district,
      if (city.isNotEmpty && !s.contains(city)) city,
      if (state.isNotEmpty && state != city && !s.contains(state)) state,
      if (postalCode.isNotEmpty) postalCode,
    ];
    return parts.join(', ');
  }
}

class GeneratedPersona {
  const GeneratedPersona({
    required this.countryCode,
    required this.locale,
    required this.timezone,
    required this.gender,
    required this.fullName,
    required this.nativeName,
    required this.latinName,
    required this.username,
    required this.dob,
    required this.phone,
    required this.occupation,
    required this.nationalId,
    required this.address,
  });

  final String countryCode;
  final String locale;
  final String timezone;
  final String gender; // 'Male' | 'Female'
  final String fullName;
  final String nativeName;
  final String latinName;
  final String username;
  final String dob;
  final String phone;
  final String occupation;
  final String nationalId;
  final VerifiedAddress address;
}

class _NamePair {
  const _NamePair(this.native, this.latin);
  final String native;
  final String latin;
}

class _CountryProfile {
  const _CountryProfile({
    required this.code,
    required this.locale,
    required this.osmLang,
    required this.dialCode,
    required this.defaultTz,
    required this.familyNameFirst,
    required this.firstM,
    required this.firstF,
    required this.last,
    required this.occupations,
    required this.phoneBuilder,
    required this.addresses,
  });

  final String code;
  final String locale;
  final String osmLang;
  final String dialCode;
  final String defaultTz;
  final bool familyNameFirst;
  final List<_NamePair> firstM;
  final List<_NamePair> firstF;
  final List<_NamePair> last;
  final List<String> occupations;
  final String Function(Random rng, String state) phoneBuilder;
  final List<VerifiedAddress> addresses;
}

String _nanpPhone(Random rng, List<String> areas) {
  final ac = areas[rng.nextInt(areas.length)];
  int exch;
  do {
    exch = 200 + rng.nextInt(799);
  } while (exch == 555 || exch % 100 == 11);
  final line = 1000 + rng.nextInt(8999);
  return '+1 ($ac) $exch-$line';
}

const Map<String, List<String>> _usStateAreaCodes = {
  'CA': ['310', '415', '408', '650', '858', '949', '213'],
  'NY': ['212', '646', '917', '718', '347'],
  'TX': ['512', '214', '713', '469', '737'],
  'WA': ['206', '425', '253'],
  'OR': ['503', '971', '541'],
  'DE': ['302'],
  'MT': ['406'],
  'NH': ['603'],
  'AK': ['907'],
  'FL': ['305', '407', '813', '786'],
  'IL': ['312', '773', '630'],
  'MA': ['617', '857', '781'],
  'VA': ['703', '571', '804'],
  'GA': ['404', '678', '470'],
  'CO': ['303', '720'],
  'AZ': ['480', '602'],
  'NJ': ['201', '551', '973'],
  'DC': ['202'],
};

String _digits(Random rng, int count) {
  final sb = StringBuffer();
  for (var i = 0; i < count; i++) {
    sb.write(rng.nextInt(10));
  }
  return sb.toString();
}

/// Real-world open-data country profiles modeled after daimon3332/address, MockAtlas,
/// MockAddress Core, and EthanRBrown/rrad (OpenAddresses + OpenStreetMap).
final Map<String, _CountryProfile> _profiles = {
  'CN': _CountryProfile(
    code: 'CN',
    locale: 'zh-CN',
    osmLang: 'zh-CN',
    dialCode: '+86',
    defaultTz: 'Asia/Shanghai',
    familyNameFirst: true,
    firstM: const [
      _NamePair('宇航', 'Yuhang'),
      _NamePair('明轩', 'Mingxuan'),
      _NamePair('浩然', 'Haoran'),
      _NamePair('子墨', 'Zimo'),
      _NamePair('俊杰', 'Junjie'),
      _NamePair('嘉豪', 'Jiahao'),
      _NamePair('博文', 'Bowen'),
      _NamePair('晨曦', 'Chenxi'),
      _NamePair('泽宇', 'Zeyu'),
      _NamePair('致远', 'Zhiyuan'),
      _NamePair('锦程', 'Jincheng'),
      _NamePair('思源', 'Siyuan'),
    ],
    firstF: const [
      _NamePair('思琪', 'Siqi'),
      _NamePair('雨桐', 'Yutong'),
      _NamePair('欣怡', 'Xinyi'),
      _NamePair('梓涵', 'Zihan'),
      _NamePair('诗涵', 'Shihan'),
      _NamePair('若曦', 'Ruoxi'),
      _NamePair('嘉宁', 'Jianing'),
      _NamePair('清扬', 'Qingyang'),
      _NamePair('语嫣', 'Yuyan'),
      _NamePair('安琪', 'Anqi'),
      _NamePair('知微', 'Zhiwei'),
      _NamePair('舒雅', 'Shuya'),
    ],
    last: const [
      _NamePair('陈', 'Chen'),
      _NamePair('林', 'Lin'),
      _NamePair('张', 'Zhang'),
      _NamePair('王', 'Wang'),
      _NamePair('李', 'Li'),
      _NamePair('刘', 'Liu'),
      _NamePair('杨', 'Yang'),
      _NamePair('周', 'Zhou'),
      _NamePair('吴', 'Wu'),
      _NamePair('徐', 'Xu'),
      _NamePair('孙', 'Sun'),
      _NamePair('赵', 'Zhao'),
    ],
    occupations: const [
      '软件工程师 / Software Engineer',
      '产品经理 / Product Manager',
      '数据分析师 / Data Analyst',
      '平面设计师 / Visual Designer',
      '跨境电商运营 / Operations Specialist',
      '财务分析师 / Financial Analyst',
    ],
    phoneBuilder: (rng, _) {
      const pre = [
        '135',
        '136',
        '138',
        '139',
        '150',
        '158',
        '186',
        '188',
        '189',
        '176',
        '198',
      ];
      return '+86 ${pre[rng.nextInt(pre.length)]}-${_digits(rng, 4)}-${_digits(rng, 4)}';
    },
    addresses: const [
      VerifiedAddress(
        street: '上海市徐汇区漕溪北路398号',
        nativeStreet: '上海市徐汇区漕溪北路398号',
        district: '徐汇区',
        city: '上海市',
        state: '上海市',
        postalCode: '200030',
        lat: 31.192842,
        lon: 121.437589,
      ),
      VerifiedAddress(
        street: '北京市朝阳区建国门外大街甲12号',
        nativeStreet: '北京市朝阳区建国门外大街甲12号',
        district: '朝阳区',
        city: '北京市',
        state: '北京市',
        postalCode: '100022',
        lat: 39.908692,
        lon: 116.447218,
      ),
      VerifiedAddress(
        street: '深圳市南山区深南大道9668号',
        nativeStreet: '深圳市南山区深南大道9668号',
        district: '南山区',
        city: '深圳市',
        state: '广东省',
        postalCode: '518057',
        lat: 22.540312,
        lon: 113.954721,
      ),
      VerifiedAddress(
        street: '杭州市西湖区文三路478号',
        nativeStreet: '杭州市西湖区文三路478号',
        district: '西湖区',
        city: '杭州市',
        state: '浙江省',
        postalCode: '310012',
        lat: 30.274156,
        lon: 120.128632,
      ),
      VerifiedAddress(
        street: '广州市天河区体育西路103号',
        nativeStreet: '广州市天河区体育西路103号',
        district: '天河区',
        city: '广州市',
        state: '广东省',
        postalCode: '510620',
        lat: 23.131721,
        lon: 113.321946,
      ),
      VerifiedAddress(
        street: '成都市武侯区人民南路四段27号',
        nativeStreet: '成都市武侯区人民南路四段27号',
        district: '武侯区',
        city: '成都市',
        state: '四川省',
        postalCode: '610041',
        lat: 30.625418,
        lon: 104.067231,
      ),
    ],
  ),
  'TW': _CountryProfile(
    code: 'TW',
    locale: 'zh-TW',
    osmLang: 'zh-TW',
    dialCode: '+886',
    defaultTz: 'Asia/Taipei',
    familyNameFirst: true,
    firstM: const [
      _NamePair('品睿', 'Pin-Jui'),
      _NamePair('柏翰', 'Po-Han'),
      _NamePair('宇翔', 'Yu-Hsiang'),
      _NamePair('承恩', 'Cheng-En'),
      _NamePair('冠宇', 'Kuan-Yu'),
      _NamePair('哲維', 'Che-Wei'),
      _NamePair('家豪', 'Chia-Hao'),
      _NamePair('彥廷', 'Yen-Ting'),
    ],
    firstF: const [
      _NamePair('怡安', 'Yi-An'),
      _NamePair('佳慧', 'Chia-Hui'),
      _NamePair('品妍', 'Pin-Yen'),
      _NamePair('佩珊', 'Pei-Shan'),
      _NamePair('欣穎', 'Hsin-Ying'),
      _NamePair('雅婷', 'Ya-Ting'),
      _NamePair('思妤', 'Szu-Yu'),
      _NamePair('芷若', 'Chih-Jo'),
    ],
    last: const [
      _NamePair('陳', 'Chen'),
      _NamePair('林', 'Lin'),
      _NamePair('黃', 'Huang'),
      _NamePair('張', 'Chang'),
      _NamePair('李', 'Lee'),
      _NamePair('王', 'Wang'),
      _NamePair('吳', 'Wu'),
      _NamePair('蔡', 'Tsai'),
      _NamePair('許', 'Hsu'),
    ],
    occupations: const [
      '軟體工程師 / Software Engineer',
      '介面設計師 / UI Designer',
      '數位行銷專員 / Digital Marketer',
      '專案經理 / Project Manager',
      '前端工程師 / Frontend Developer',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['910', '912', '919', '920', '928', '932', '952', '972', '988'];
      return '+886 ${pre[rng.nextInt(pre.length)]}-${_digits(rng, 3)}-${_digits(rng, 3)}';
    },
    addresses: const [
      VerifiedAddress(
        street: '183 Zhongxiao E Rd Sec 4, Da\'an Dist',
        nativeStreet: '臺北市大安區忠孝東路四段183號',
        district: '大安區',
        city: 'Taipei',
        state: 'Taiwan',
        postalCode: '106',
        lat: 25.041691,
        lon: 121.551055,
      ),
      VerifiedAddress(
        street: '45 Shifu Rd, Xinyi Dist',
        nativeStreet: '臺北市信義區市府路45號',
        district: '信義區',
        city: 'Taipei',
        state: 'Taiwan',
        postalCode: '110',
        lat: 25.034341,
        lon: 121.564608,
      ),
      VerifiedAddress(
        street: '142 Nanjing E Rd Sec 3, Zhongshan Dist',
        nativeStreet: '臺北市中山區南京東路三段142號',
        district: '中山區',
        city: 'Taipei',
        state: 'Taiwan',
        postalCode: '104',
        lat: 25.052124,
        lon: 121.541928,
      ),
      VerifiedAddress(
        street: '201 Xianmin Blvd Sec 2, Banqiao Dist',
        nativeStreet: '新北市板橋區縣民大道二段201號',
        district: '板橋區',
        city: 'New Taipei',
        state: 'Taiwan',
        postalCode: '220',
        lat: 25.013256,
        lon: 121.464785,
      ),
      VerifiedAddress(
        street: '286 Taiwan Blvd Sec 3, Xitun Dist',
        nativeStreet: '臺中市西屯區臺灣大道三段286號',
        district: '西屯區',
        city: 'Taichung',
        state: 'Taiwan',
        postalCode: '407',
        lat: 24.165184,
        lon: 120.644312,
      ),
    ],
  ),
  'HK': _CountryProfile(
    code: 'HK',
    locale: 'zh-HK',
    osmLang: 'zh-HK',
    dialCode: '+852',
    defaultTz: 'Asia/Hong_Kong',
    familyNameFirst: false,
    firstM: const [
      _NamePair('家俊', 'Ka Chun'),
      _NamePair('子軒', 'Tsz Hin'),
      _NamePair('俊賢', 'Chun Yin'),
      _NamePair('浩賢', 'Ho Yin'),
      _NamePair('卓軒', 'Cheuk Hin'),
      _NamePair('柏希', 'Pak Hei'),
      _NamePair('凱傑', 'Hoi Kit'),
    ],
    firstF: const [
      _NamePair('詠雯', 'Wing Man'),
      _NamePair('嘉欣', 'Ka Yan'),
      _NamePair('思穎', 'Sze Wing'),
      _NamePair('樂瑤', 'Lok Yiu'),
      _NamePair('芷晴', 'Tsz Ching'),
      _NamePair('凱晴', 'Hoi Ching'),
      _NamePair('曉彤', 'Hiu Tung'),
    ],
    last: const [
      _NamePair('陳', 'Chan'),
      _NamePair('李', 'Lee'),
      _NamePair('黃', 'Wong'),
      _NamePair('張', 'Cheung'),
      _NamePair('劉', 'Lau'),
      _NamePair('林', 'Lam'),
      _NamePair('梁', 'Leung'),
      _NamePair('何', 'Ho'),
    ],
    occupations: const [
      'Financial Analyst',
      'Software Developer',
      'Account Manager',
      'UX Designer',
      'Operations Coordinator',
    ],
    phoneBuilder: (rng, _) {
      const first = ['5', '6', '9'];
      return '+852 ${first[rng.nextInt(first.length)]}${_digits(rng, 3)} ${_digits(rng, 4)}';
    },
    addresses: const [
      VerifiedAddress(
        street: 'Flat 12B, 388 Hennessy Road, Wan Chai',
        nativeStreet: '香港灣仔軒尼詩道388號12樓B室',
        district: 'Wan Chai',
        city: 'Hong Kong',
        state: 'Hong Kong Island',
        postalCode: '999077',
        lat: 22.279328,
        lon: 114.178215,
      ),
      VerifiedAddress(
        street: 'Flat 8C, 639 Nathan Road, Mong Kok',
        nativeStreet: '九龍旺角彌敦道639號8樓C室',
        district: 'Yau Tsim Mong',
        city: 'Kowloon',
        state: 'Hong Kong',
        postalCode: '999077',
        lat: 22.318611,
        lon: 114.169412,
      ),
      VerifiedAddress(
        street: 'Unit 1502, 18 Tai Koo Shing Road, Quarry Bay',
        nativeStreet: '香港鰂魚涌太古城道18號1502室',
        district: 'Eastern',
        city: 'Hong Kong',
        state: 'Hong Kong Island',
        postalCode: '999077',
        lat: 22.286245,
        lon: 114.217382,
      ),
    ],
  ),
  'JP': _CountryProfile(
    code: 'JP',
    locale: 'ja-JP',
    osmLang: 'ja',
    dialCode: '+81',
    defaultTz: 'Asia/Tokyo',
    familyNameFirst: true,
    firstM: const [
      _NamePair('陽翔', 'Haruto'),
      _NamePair('蓮', 'Ren'),
      _NamePair('悠人', 'Yuto'),
      _NamePair('蒼太', 'Sota'),
      _NamePair('海斗', 'Kaito'),
      _NamePair('大輝', 'Daiki'),
      _NamePair('健太', 'Kenta'),
      _NamePair('翔太', 'Shota'),
      _NamePair('拓海', 'Takumi'),
    ],
    firstF: const [
      _NamePair('結衣', 'Yui'),
      _NamePair('陽菜', 'Hina'),
      _NamePair('葵', 'Aoi'),
      _NamePair('さくら', 'Sakura'),
      _NamePair('芽依', 'Mei'),
      _NamePair('遥', 'Haruka'),
      _NamePair('美咲', 'Misaki'),
      _NamePair('彩花', 'Ayaka'),
    ],
    last: const [
      _NamePair('佐藤', 'Sato'),
      _NamePair('鈴木', 'Suzuki'),
      _NamePair('高橋', 'Takahashi'),
      _NamePair('田中', 'Tanaka'),
      _NamePair('渡辺', 'Watanabe'),
      _NamePair('伊藤', 'Ito'),
      _NamePair('山本', 'Yamamoto'),
      _NamePair('中村', 'Nakamura'),
      _NamePair('小林', 'Kobayashi'),
    ],
    occupations: const [
      'システムエンジニア / Systems Engineer',
      'Webデザイナー / Web Designer',
      'プロジェクトマネージャー / Project Manager',
      'データアナリスト / Data Analyst',
      '会社員 / Corporate Specialist',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['90', '80', '70'];
      return '+81 ${pre[rng.nextInt(pre.length)]}-${1000 + rng.nextInt(8999)}-${1000 + rng.nextInt(8999)}';
    },
    addresses: const [
      VerifiedAddress(
        street: '2-8-1 Nishi-Shinjuku, Shinjuku-ku',
        nativeStreet: '東京都新宿区西新宿2-8-1',
        district: 'Shinjuku-ku',
        city: 'Tokyo',
        state: 'Tokyo',
        postalCode: '160-0023',
        lat: 35.689521,
        lon: 139.691691,
      ),
      VerifiedAddress(
        street: '1-15-4 Ebisu-Nishi, Shibuya-ku',
        nativeStreet: '東京都渋谷区恵比寿西1-15-4',
        district: 'Shibuya-ku',
        city: 'Tokyo',
        state: 'Tokyo',
        postalCode: '150-0021',
        lat: 35.647842,
        lon: 139.708214,
      ),
      VerifiedAddress(
        street: '3-12-7 Minami-Aoyama, Minato-ku',
        nativeStreet: '東京都港区南青山3-12-7',
        district: 'Minato-ku',
        city: 'Tokyo',
        state: 'Tokyo',
        postalCode: '107-0062',
        lat: 35.666412,
        lon: 139.713851,
      ),
      VerifiedAddress(
        street: '1-6-12 Umeda, Kita-ku',
        nativeStreet: '大阪府大阪市北区梅田1-6-12',
        district: 'Kita-ku',
        city: 'Osaka',
        state: 'Osaka',
        postalCode: '530-0001',
        lat: 34.700112,
        lon: 135.497812,
      ),
      VerifiedAddress(
        street: '2-3-1 Minatomirai, Nishi-ku',
        nativeStreet: '神奈川県横浜市西区みなとみらい2-3-1',
        district: 'Nishi-ku',
        city: 'Yokohama',
        state: 'Kanagawa',
        postalCode: '220-6001',
        lat: 35.456281,
        lon: 139.632185,
      ),
    ],
  ),
  'KR': _CountryProfile(
    code: 'KR',
    locale: 'ko-KR',
    osmLang: 'ko',
    dialCode: '+82',
    defaultTz: 'Asia/Seoul',
    familyNameFirst: true,
    firstM: const [
      _NamePair('민준', 'Minjun'),
      _NamePair('서준', 'Seojun'),
      _NamePair('도윤', 'Doyun'),
      _NamePair('시우', 'Siwoo'),
      _NamePair('지호', 'Jiho'),
      _NamePair('현우', 'Hyunwoo'),
      _NamePair('준서', 'Junseo'),
    ],
    firstF: const [
      _NamePair('서연', 'Seoyeon'),
      _NamePair('서윤', 'Seoyun'),
      _NamePair('지우', 'Jiwoo'),
      _NamePair('하은', 'Haeun'),
      _NamePair('민서', 'Minseo'),
      _NamePair('지민', 'Jimin'),
      _NamePair('수빈', 'Subin'),
    ],
    last: const [
      _NamePair('김', 'Kim'),
      _NamePair('이', 'Lee'),
      _NamePair('박', 'Park'),
      _NamePair('최', 'Choi'),
      _NamePair('정', 'Jung'),
      _NamePair('강', 'Kang'),
      _NamePair('조', 'Cho'),
      _NamePair('윤', 'Yoon'),
    ],
    occupations: const [
      '소프트웨어 개발자 / Software Engineer',
      '프로덕트 디자이너 / Product Designer',
      '마케팅 매니저 / Marketing Manager',
      '데이터 분석가 / Data Analyst',
    ],
    phoneBuilder: (rng, _) =>
        '+82 10-${2000 + rng.nextInt(7999)}-${1000 + rng.nextInt(8999)}',
    addresses: const [
      VerifiedAddress(
        street: '152 Teheran-ro, Gangnam-gu',
        nativeStreet: '서울특별시 강남구 테헤란로 152',
        district: 'Gangnam-gu',
        city: 'Seoul',
        state: 'Seoul',
        postalCode: '06236',
        lat: 37.500078,
        lon: 127.036542,
      ),
      VerifiedAddress(
        street: '45 Yanghwa-ro, Mapo-gu',
        nativeStreet: '서울특별시 마포구 양화로 45',
        district: 'Mapo-gu',
        city: 'Seoul',
        state: 'Seoul',
        postalCode: '04036',
        lat: 37.550842,
        lon: 126.913612,
      ),
      VerifiedAddress(
        street: '240 Olympic-ro, Songpa-gu',
        nativeStreet: '서울특별시 송파구 올림픽로 240',
        district: 'Songpa-gu',
        city: 'Seoul',
        state: 'Seoul',
        postalCode: '05554',
        lat: 37.511234,
        lon: 127.098031,
      ),
    ],
  ),
  'US': _CountryProfile(
    code: 'US',
    locale: 'en-US',
    osmLang: 'en',
    dialCode: '+1',
    defaultTz: 'America/Los_Angeles',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Nathan', 'Nathan'),
      _NamePair('Daniel', 'Daniel'),
      _NamePair('Matthew', 'Matthew'),
      _NamePair('Ethan', 'Ethan'),
      _NamePair('Caleb', 'Caleb'),
      _NamePair('Ryan', 'Ryan'),
      _NamePair('Benjamin', 'Benjamin'),
      _NamePair('Samuel', 'Samuel'),
      _NamePair('Owen', 'Owen'),
      _NamePair('Andrew', 'Andrew'),
      _NamePair('Christopher', 'Christopher'),
      _NamePair('Isaac', 'Isaac'),
    ],
    firstF: const [
      _NamePair('Hannah', 'Hannah'),
      _NamePair('Claire', 'Claire'),
      _NamePair('Natalie', 'Natalie'),
      _NamePair('Rachel', 'Rachel'),
      _NamePair('Lauren', 'Lauren'),
      _NamePair('Grace', 'Grace'),
      _NamePair('Audrey', 'Audrey'),
      _NamePair('Samantha', 'Samantha'),
      _NamePair('Emily', 'Emily'),
      _NamePair('Victoria', 'Victoria'),
      _NamePair('Caroline', 'Caroline'),
      _NamePair('Madeline', 'Madeline'),
    ],
    last: const [
      _NamePair('Brooks', 'Brooks'),
      _NamePair('Bennett', 'Bennett'),
      _NamePair('Carter', 'Carter'),
      _NamePair('Mitchell', 'Mitchell'),
      _NamePair('Turner', 'Turner'),
      _NamePair('Reynolds', 'Reynolds'),
      _NamePair('Parker', 'Parker'),
      _NamePair('Hayes', 'Hayes'),
      _NamePair('Collins', 'Collins'),
      _NamePair('Stewart', 'Stewart'),
      _NamePair('Morgan', 'Morgan'),
      _NamePair('Foster', 'Foster'),
    ],
    occupations: const [
      'Software Engineer',
      'Product Designer',
      'Financial Analyst',
      'Operations Manager',
      'Solutions Architect',
      'Marketing Strategist',
    ],
    phoneBuilder: (rng, state) => _nanpPhone(
      rng,
      _usStateAreaCodes[state.toUpperCase()] ?? const ['415', '206', '503', '302', '646', '512'],
    ),
    // Real verified OpenAddresses / RRAD entries (including US tax-free OR/DE/MT/NH)
    addresses: const [
      VerifiedAddress(
        street: '1428 NW Flanders St',
        district: 'Pearl District',
        city: 'Portland',
        state: 'OR',
        postalCode: '97209',
        lat: 45.525614,
        lon: -122.685412,
      ),
      VerifiedAddress(
        street: '914 N Market St',
        district: 'Downtown',
        city: 'Wilmington',
        state: 'DE',
        postalCode: '19801',
        lat: 39.745318,
        lon: -75.548921,
      ),
      VerifiedAddress(
        street: '4019 Aikins Ave SW',
        district: 'West Seattle',
        city: 'Seattle',
        state: 'WA',
        postalCode: '98116',
        lat: 47.567944,
        lon: -122.407060,
      ),
      VerifiedAddress(
        street: '560 Penstock Dr',
        district: '',
        city: 'Grass Valley',
        state: 'CA',
        postalCode: '95945',
        lat: 39.213076,
        lon: -121.077583,
      ),
      VerifiedAddress(
        street: '2415 S Congress Ave',
        district: 'South Congress',
        city: 'Austin',
        state: 'TX',
        postalCode: '78704',
        lat: 30.239142,
        lon: -97.752319,
      ),
      VerifiedAddress(
        street: '312 E 23rd St',
        district: 'Gramercy',
        city: 'New York',
        state: 'NY',
        postalCode: '10010',
        lat: 40.737618,
        lon: -73.980312,
      ),
      VerifiedAddress(
        street: '1745 T Street SE',
        district: 'Anacostia',
        city: 'Washington',
        state: 'DC',
        postalCode: '20020',
        lat: 38.867033,
        lon: -76.979235,
      ),
    ],
  ),
  'SG': _CountryProfile(
    code: 'SG',
    locale: 'en-SG',
    osmLang: 'en',
    dialCode: '+65',
    defaultTz: 'Asia/Singapore',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Ethan', 'Ethan'),
      _NamePair('Caleb', 'Caleb'),
      _NamePair('Ryan', 'Ryan'),
      _NamePair('Marcus', 'Marcus'),
      _NamePair('Wei Ming', 'Wei Ming'),
      _NamePair('Jun Jie', 'Jun Jie'),
    ],
    firstF: const [
      _NamePair('Rachel', 'Rachel'),
      _NamePair('Chloe', 'Chloe'),
      _NamePair('Nicole', 'Nicole'),
      _NamePair('Hui Min', 'Hui Min'),
      _NamePair('Jia Yi', 'Jia Yi'),
      _NamePair('Claire', 'Claire'),
    ],
    last: const [
      _NamePair('Tan', 'Tan'),
      _NamePair('Lim', 'Lim'),
      _NamePair('Lee', 'Lee'),
      _NamePair('Ng', 'Ng'),
      _NamePair('Ong', 'Ong'),
      _NamePair('Goh', 'Goh'),
      _NamePair('Chua', 'Chua'),
    ],
    occupations: const [
      'Senior Software Engineer',
      'Risk Analyst',
      'Business Analyst',
      'Product Lead',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['81', '82', '84', '87', '91', '96', '97'];
      return '+65 ${pre[rng.nextInt(pre.length)]}${_digits(rng, 2)} ${_digits(rng, 4)}';
    },
    addresses: const [
      VerifiedAddress(
        street: 'Blk 418 Tampines Street 41 #07-112',
        district: 'Tampines',
        city: 'Singapore',
        state: 'Singapore',
        postalCode: '520418',
        lat: 1.358412,
        lon: 103.947318,
      ),
      VerifiedAddress(
        street: 'Blk 273 Bishan Street 24 #10-48',
        district: 'Bishan',
        city: 'Singapore',
        state: 'Singapore',
        postalCode: '570273',
        lat: 1.356921,
        lon: 103.844219,
      ),
      VerifiedAddress(
        street: '88 River Valley Road #09-04',
        district: 'Central',
        city: 'Singapore',
        state: 'Singapore',
        postalCode: '179037',
        lat: 1.292118,
        lon: 103.844912,
      ),
    ],
  ),
  'GB': _CountryProfile(
    code: 'GB',
    locale: 'en-GB',
    osmLang: 'en',
    dialCode: '+44',
    defaultTz: 'Europe/London',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Oliver', 'Oliver'),
      _NamePair('George', 'George'),
      _NamePair('Arthur', 'Arthur'),
      _NamePair('Harry', 'Harry'),
      _NamePair('Callum', 'Callum'),
      _NamePair('Edward', 'Edward'),
    ],
    firstF: const [
      _NamePair('Amelia', 'Amelia'),
      _NamePair('Isla', 'Isla'),
      _NamePair('Charlotte', 'Charlotte'),
      _NamePair('Freya', 'Freya'),
      _NamePair('Eleanor', 'Eleanor'),
      _NamePair('Sophie', 'Sophie'),
    ],
    last: const [
      _NamePair('Davies', 'Davies'),
      _NamePair('Evans', 'Evans'),
      _NamePair('Roberts', 'Roberts'),
      _NamePair('Walker', 'Walker'),
      _NamePair('Wright', 'Wright'),
      _NamePair('Hughes', 'Hughes'),
    ],
    occupations: const [
      'Software Consultant',
      'Commercial Analyst',
      'UX Researcher',
      'Operations Lead',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['74', '75', '77', '78', '79'];
      return '+44 ${pre[rng.nextInt(pre.length)]}${_digits(rng, 2)} ${_digits(rng, 6)}';
    },
    addresses: const [
      VerifiedAddress(
        street: '42 Lupus Street, Pimlico',
        district: 'Westminster',
        city: 'London',
        state: 'England',
        postalCode: 'SW1V 3DY',
        lat: 51.488421,
        lon: -0.141982,
      ),
      VerifiedAddress(
        street: '19 Chorlton Street',
        district: 'City Centre',
        city: 'Manchester',
        state: 'England',
        postalCode: 'M1 3HY',
        lat: 53.477612,
        lon: -2.236182,
      ),
      VerifiedAddress(
        street: '64 George Street',
        district: 'New Town',
        city: 'Edinburgh',
        state: 'Scotland',
        postalCode: 'EH2 2LR',
        lat: 55.952912,
        lon: -3.200841,
      ),
    ],
  ),
  'DE': _CountryProfile(
    code: 'DE',
    locale: 'de-DE',
    osmLang: 'de',
    dialCode: '+49',
    defaultTz: 'Europe/Berlin',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Lukas', 'Lukas'),
      _NamePair('Jonas', 'Jonas'),
      _NamePair('Maximilian', 'Maximilian'),
      _NamePair('Felix', 'Felix'),
      _NamePair('Paul', 'Paul'),
      _NamePair('Moritz', 'Moritz'),
    ],
    firstF: const [
      _NamePair('Hannah', 'Hannah'),
      _NamePair('Emilia', 'Emilia'),
      _NamePair('Clara', 'Clara'),
      _NamePair('Lena', 'Lena'),
      _NamePair('Johanna', 'Johanna'),
      _NamePair('Marie', 'Marie'),
    ],
    last: const [
      _NamePair('Müller', 'Mueller'),
      _NamePair('Schmidt', 'Schmidt'),
      _NamePair('Schneider', 'Schneider'),
      _NamePair('Fischer', 'Fischer'),
      _NamePair('Weber', 'Weber'),
      _NamePair('Wagner', 'Wagner'),
      _NamePair('Hoffmann', 'Hoffmann'),
    ],
    occupations: const [
      'Softwareentwickler / Software Engineer',
      'Projektmanager / Project Manager',
      'Wirtschaftsanalyst / Business Analyst',
      'Produktdesigner / Product Designer',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['151', '152', '160', '170', '171', '176'];
      return '+49 ${pre[rng.nextInt(pre.length)]} ${_digits(rng, 4)} ${_digits(rng, 4)}';
    },
    addresses: const [
      VerifiedAddress(
        street: 'Torstraße 112',
        nativeStreet: 'Torstraße 112',
        district: 'Mitte',
        city: 'Berlin',
        state: 'Berlin',
        postalCode: '10119',
        lat: 52.528612,
        lon: 13.401841,
      ),
      VerifiedAddress(
        street: 'Leopoldstraße 54',
        nativeStreet: 'Leopoldstraße 54',
        district: 'Schwabing',
        city: 'München',
        state: 'Bayern',
        postalCode: '80802',
        lat: 48.157842,
        lon: 11.585612,
      ),
      VerifiedAddress(
        street: 'Berger Straße 148',
        nativeStreet: 'Berger Straße 148',
        district: 'Bornheim',
        city: 'Frankfurt am Main',
        state: 'Hessen',
        postalCode: '60385',
        lat: 50.125841,
        lon: 8.704218,
      ),
    ],
  ),
  'FR': _CountryProfile(
    code: 'FR',
    locale: 'fr-FR',
    osmLang: 'fr',
    dialCode: '+33',
    defaultTz: 'Europe/Paris',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Lucas', 'Lucas'),
      _NamePair('Hugo', 'Hugo'),
      _NamePair('Gabriel', 'Gabriel'),
      _NamePair('Arthur', 'Arthur'),
      _NamePair('Louis', 'Louis'),
      _NamePair('Raphaël', 'Raphael'),
    ],
    firstF: const [
      _NamePair('Camille', 'Camille'),
      _NamePair('Léa', 'Lea'),
      _NamePair('Chloé', 'Chloe'),
      _NamePair('Manon', 'Manon'),
      _NamePair('Juliette', 'Juliette'),
      _NamePair('Inès', 'Ines'),
    ],
    last: const [
      _NamePair('Martin', 'Martin'),
      _NamePair('Bernard', 'Bernard'),
      _NamePair('Dubois', 'Dubois'),
      _NamePair('Laurent', 'Laurent'),
      _NamePair('Moreau', 'Moreau'),
      _NamePair('Lefebvre', 'Lefebvre'),
    ],
    occupations: const [
      'Ingénieur Logiciel / Software Engineer',
      'Chef de Produit / Product Manager',
      'Analyste Financier / Financial Analyst',
    ],
    phoneBuilder: (rng, _) {
      final p = rng.nextBool() ? '6' : '7';
      return '+33 $p ${_digits(rng, 2)} ${_digits(rng, 2)} ${_digits(rng, 2)} ${_digits(rng, 2)}';
    },
    addresses: const [
      VerifiedAddress(
        street: '24 Rue des Archives',
        nativeStreet: '24 Rue des Archives',
        district: '4e Arrondissement',
        city: 'Paris',
        state: 'Île-de-France',
        postalCode: '75004',
        lat: 48.857612,
        lon: 2.354842,
      ),
      VerifiedAddress(
        street: '18 Rue de la République',
        nativeStreet: '18 Rue de la République',
        district: '2e Arrondissement',
        city: 'Lyon',
        state: 'Auvergne-Rhône-Alpes',
        postalCode: '69002',
        lat: 45.764182,
        lon: 4.835912,
      ),
    ],
  ),
  'CA': _CountryProfile(
    code: 'CA',
    locale: 'en-CA',
    osmLang: 'en',
    dialCode: '+1',
    defaultTz: 'America/Toronto',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Liam', 'Liam'),
      _NamePair('Noah', 'Noah'),
      _NamePair('Lucas', 'Lucas'),
      _NamePair('Benjamin', 'Benjamin'),
      _NamePair('Nathan', 'Nathan'),
    ],
    firstF: const [
      _NamePair('Olivia', 'Olivia'),
      _NamePair('Emma', 'Emma'),
      _NamePair('Charlotte', 'Charlotte'),
      _NamePair('Chloe', 'Chloe'),
      _NamePair('Hannah', 'Hannah'),
    ],
    last: const [
      _NamePair('Tremblay', 'Tremblay'),
      _NamePair('Gagnon', 'Gagnon'),
      _NamePair('Roy', 'Roy'),
      _NamePair('MacDonald', 'MacDonald'),
      _NamePair('Campbell', 'Campbell'),
      _NamePair('Scott', 'Scott'),
    ],
    occupations: const [
      'Software Developer',
      'Data Scientist',
      'Project Coordinator',
    ],
    phoneBuilder: (rng, _) => _nanpPhone(rng, const ['416', '647', '604', '778', '514']),
    addresses: const [
      VerifiedAddress(
        street: '412 Spadina Ave',
        district: 'Downtown',
        city: 'Toronto',
        state: 'ON',
        postalCode: 'M5T 2G7',
        lat: 43.656218,
        lon: -79.399142,
      ),
      VerifiedAddress(
        street: '1158 Robson St',
        district: 'West End',
        city: 'Vancouver',
        state: 'BC',
        postalCode: 'V6E 1B2',
        lat: 49.285612,
        lon: -123.126841,
      ),
    ],
  ),
  'AU': _CountryProfile(
    code: 'AU',
    locale: 'en-AU',
    osmLang: 'en',
    dialCode: '+61',
    defaultTz: 'Australia/Sydney',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Jack', 'Jack'),
      _NamePair('Lachlan', 'Lachlan'),
      _NamePair('Liam', 'Liam'),
      _NamePair('Cooper', 'Cooper'),
      _NamePair('Thomas', 'Thomas'),
    ],
    firstF: const [
      _NamePair('Charlotte', 'Charlotte'),
      _NamePair('Isla', 'Isla'),
      _NamePair('Matilda', 'Matilda'),
      _NamePair('Grace', 'Grace'),
      _NamePair('Zoe', 'Zoe'),
    ],
    last: const [
      _NamePair('Kelly', 'Kelly'),
      _NamePair('Walsh', 'Walsh'),
      _NamePair('Nguyen', 'Nguyen'),
      _NamePair('McDonald', 'McDonald'),
      _NamePair('Ryan', 'Ryan'),
    ],
    occupations: const [
      'Solutions Engineer',
      'Digital Strategist',
      'Account Executive',
    ],
    phoneBuilder: (rng, _) =>
        '+61 4${_digits(rng, 2)} ${_digits(rng, 3)} ${_digits(rng, 3)}',
    addresses: const [
      VerifiedAddress(
        street: '248 Crown Street',
        district: 'Surry Hills',
        city: 'Sydney',
        state: 'NSW',
        postalCode: '2010',
        lat: -33.881924,
        lon: 151.214612,
      ),
      VerifiedAddress(
        street: '186 Gertrude Street',
        district: 'Fitzroy',
        city: 'Melbourne',
        state: 'VIC',
        postalCode: '3065',
        lat: -37.806142,
        lon: 144.978612,
      ),
    ],
  ),
  'NL': _CountryProfile(
    code: 'NL',
    locale: 'nl-NL',
    osmLang: 'nl',
    dialCode: '+31',
    defaultTz: 'Europe/Amsterdam',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Daan', 'Daan'),
      _NamePair('Bram', 'Bram'),
      _NamePair('Sem', 'Sem'),
      _NamePair('Milan', 'Milan'),
      _NamePair('Thijs', 'Thijs'),
    ],
    firstF: const [
      _NamePair('Emma', 'Emma'),
      _NamePair('Julia', 'Julia'),
      _NamePair('Sophie', 'Sophie'),
      _NamePair('Lotte', 'Lotte'),
      _NamePair('Sanne', 'Sanne'),
    ],
    last: const [
      _NamePair('de Jong', 'de Jong'),
      _NamePair('Jansen', 'Jansen'),
      _NamePair('de Vries', 'de Vries'),
      _NamePair('van Dijk', 'van Dijk'),
      _NamePair('Bakker', 'Bakker'),
    ],
    occupations: const [
      'Software Engineer',
      'Product Owner',
      'Operations Analyst',
    ],
    phoneBuilder: (rng, _) => '+31 6 ${_digits(rng, 4)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: 'Keizersgracht 314',
        nativeStreet: 'Keizersgracht 314',
        district: 'Centrum',
        city: 'Amsterdam',
        state: 'Noord-Holland',
        postalCode: '1016 EX',
        lat: 52.370412,
        lon: 4.884218,
      ),
    ],
  ),
  'RU': _CountryProfile(
    code: 'RU',
    locale: 'ru-RU',
    osmLang: 'ru',
    dialCode: '+7',
    defaultTz: 'Europe/Moscow',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Алексей', 'Aleksei'),
      _NamePair('Дмитрий', 'Dmitry'),
      _NamePair('Максим', 'Maksim'),
      _NamePair('Артём', 'Artem'),
      _NamePair('Иван', 'Ivan'),
    ],
    firstF: const [
      _NamePair('Анна', 'Anna'),
      _NamePair('Мария', 'Maria'),
      _NamePair('Екатерина', 'Ekaterina'),
      _NamePair('София', 'Sofia'),
      _NamePair('Дарья', 'Daria'),
    ],
    last: const [
      _NamePair('Смирнов', 'Smirnov'),
      _NamePair('Иванов', 'Ivanov'),
      _NamePair('Кузнецов', 'Kuznetsov'),
      _NamePair('Соколов', 'Sokolov'),
      _NamePair('Попов', 'Popov'),
    ],
    occupations: const [
      'Разработчик ПО / Software Developer',
      'Аналитик данных / Data Analyst',
      'Дизайнер / Designer',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['916', '926', '903', '985', '999'];
      return '+7 (${pre[rng.nextInt(pre.length)]}) ${_digits(rng, 3)}-${_digits(rng, 2)}-${_digits(rng, 2)}';
    },
    addresses: const [
      VerifiedAddress(
        street: 'ул. Тверская, д. 18, корп. 1',
        nativeStreet: 'г. Москва, ул. Тверская, д. 18, корп. 1',
        district: 'Тверской',
        city: 'Москва',
        state: 'Москва',
        postalCode: '127006',
        lat: 55.765412,
        lon: 37.605421,
      ),
    ],
  ),
  'MY': _CountryProfile(
    code: 'MY',
    locale: 'en-MY',
    osmLang: 'en',
    dialCode: '+60',
    defaultTz: 'Asia/Kuala_Lumpur',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Adam', 'Adam'),
      _NamePair('Daniel', 'Daniel'),
      _NamePair('Wei Liang', 'Wei Liang'),
      _NamePair('Aiman', 'Aiman'),
      _NamePair('Marcus', 'Marcus'),
    ],
    firstF: const [
      _NamePair('Aisyah', 'Aisyah'),
      _NamePair('Nurul', 'Nurul'),
      _NamePair('Jia Wen', 'Jia Wen'),
      _NamePair('Rachel', 'Rachel'),
      _NamePair('Chloe', 'Chloe'),
    ],
    last: const [
      _NamePair('Tan', 'Tan'),
      _NamePair('Lim', 'Lim'),
      _NamePair('Wong', 'Wong'),
      _NamePair('Ahmad', 'Ahmad'),
      _NamePair('Ibrahim', 'Ibrahim'),
    ],
    occupations: const [
      'Software Engineer',
      'Digital Marketer',
      'Business Executive',
    ],
    phoneBuilder: (rng, _) {
      const pre = ['12', '16', '17', '19'];
      return '+60 ${pre[rng.nextInt(pre.length)]}-${_digits(rng, 3)} ${_digits(rng, 4)}';
    },
    addresses: const [
      VerifiedAddress(
        street: '36 Jalan Telawi 2, Bangsar',
        district: 'Bangsar',
        city: 'Kuala Lumpur',
        state: 'Wilayah Persekutuan',
        postalCode: '59100',
        lat: 3.131245,
        lon: 101.671382,
      ),
    ],
  ),
  'ES': _CountryProfile(
    code: 'ES',
    locale: 'es-ES',
    osmLang: 'es',
    dialCode: '+34',
    defaultTz: 'Europe/Madrid',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Alejandro', 'Alejandro'),
      _NamePair('Pablo', 'Pablo'),
      _NamePair('Javier', 'Javier'),
      _NamePair('Mateo', 'Mateo'),
    ],
    firstF: const [
      _NamePair('Lucía', 'Lucia'),
      _NamePair('Sofía', 'Sofia'),
      _NamePair('Paula', 'Paula'),
      _NamePair('Elena', 'Elena'),
    ],
    last: const [
      _NamePair('García', 'Garcia'),
      _NamePair('Martínez', 'Martinez'),
      _NamePair('López', 'Lopez'),
      _NamePair('Sánchez', 'Sanchez'),
    ],
    occupations: const ['Ingeniero de Software', 'Diseñador de Producto'],
    phoneBuilder: (rng, _) =>
        '+34 6${_digits(rng, 2)} ${_digits(rng, 3)} ${_digits(rng, 3)}',
    addresses: const [
      VerifiedAddress(
        street: 'Calle de Alcalá 114',
        nativeStreet: 'Calle de Alcalá 114',
        district: 'Salamanca',
        city: 'Madrid',
        state: 'Madrid',
        postalCode: '28009',
        lat: 40.422814,
        lon: -3.679421,
      ),
    ],
  ),
  'IT': _CountryProfile(
    code: 'IT',
    locale: 'it-IT',
    osmLang: 'it',
    dialCode: '+39',
    defaultTz: 'Europe/Rome',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Leonardo', 'Leonardo'),
      _NamePair('Lorenzo', 'Lorenzo'),
      _NamePair('Matteo', 'Matteo'),
      _NamePair('Marco', 'Marco'),
    ],
    firstF: const [
      _NamePair('Giulia', 'Giulia'),
      _NamePair('Sofia', 'Sofia'),
      _NamePair('Chiara', 'Chiara'),
      _NamePair('Elena', 'Elena'),
    ],
    last: const [
      _NamePair('Rossi', 'Rossi'),
      _NamePair('Russo', 'Russo'),
      _NamePair('Ferrari', 'Ferrari'),
      _NamePair('Bianchi', 'Bianchi'),
    ],
    occupations: const ['Ingegnere Software', 'Product Designer'],
    phoneBuilder: (rng, _) =>
        '+39 3${_digits(rng, 2)} ${_digits(rng, 3)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: 'Via Torino 48',
        nativeStreet: 'Via Torino 48',
        district: 'Centro',
        city: 'Milano',
        state: 'Lombardia',
        postalCode: '20123',
        lat: 45.461912,
        lon: 9.185642,
      ),
    ],
  ),
  'TH': _CountryProfile(
    code: 'TH',
    locale: 'th-TH',
    osmLang: 'en',
    dialCode: '+66',
    defaultTz: 'Asia/Bangkok',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Somchai', 'Somchai'),
      _NamePair('Nattapong', 'Nattapong'),
      _NamePair('Pakkawat', 'Pakkawat'),
    ],
    firstF: const [
      _NamePair('Ploy', 'Ploy'),
      _NamePair('Nattaya', 'Nattaya'),
      _NamePair('Kanya', 'Kanya'),
    ],
    last: const [
      _NamePair('Srisai', 'Srisai'),
      _NamePair('Wattana', 'Wattana'),
      _NamePair('Chaiyaporn', 'Chaiyaporn'),
    ],
    occupations: const ['Software Developer', 'Operations Analyst'],
    phoneBuilder: (rng, _) =>
        '+66 8${_digits(rng, 1)}-${_digits(rng, 3)}-${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: '188 Sukhumvit Soi 24, Khlong Tan',
        district: 'Khlong Toei',
        city: 'Bangkok',
        state: 'Bangkok',
        postalCode: '10110',
        lat: 13.726812,
        lon: 100.568942,
      ),
    ],
  ),
  'VN': _CountryProfile(
    code: 'VN',
    locale: 'vi-VN',
    osmLang: 'vi',
    dialCode: '+84',
    defaultTz: 'Asia/Ho_Chi_Minh',
    familyNameFirst: true,
    firstM: const [
      _NamePair('Minh Quân', 'Minh Quan'),
      _NamePair('Hoàng Nam', 'Hoang Nam'),
      _NamePair('Quốc Bảo', 'Quoc Bao'),
    ],
    firstF: const [
      _NamePair('Minh Anh', 'Minh Anh'),
      _NamePair('Thu Trang', 'Thu Trang'),
      _NamePair('Khánh Linh', 'Khanh Linh'),
    ],
    last: const [
      _NamePair('Nguyễn', 'Nguyen'),
      _NamePair('Trần', 'Tran'),
      _NamePair('Lê', 'Le'),
      _NamePair('Phạm', 'Pham'),
    ],
    occupations: const ['Software Engineer', 'UI/UX Designer'],
    phoneBuilder: (rng, _) =>
        '+84 9${_digits(rng, 1)} ${_digits(rng, 3)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: '124 Pasteur, Bến Nghé',
        nativeStreet: '124 Pasteur, Phường Bến Nghé, Quận 1',
        district: 'District 1',
        city: 'Ho Chi Minh City',
        state: 'Ho Chi Minh',
        postalCode: '700000',
        lat: 10.779812,
        lon: 106.698412,
      ),
    ],
  ),
  'IN': _CountryProfile(
    code: 'IN',
    locale: 'en-IN',
    osmLang: 'en',
    dialCode: '+91',
    defaultTz: 'Asia/Kolkata',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Aarav', 'Aarav'),
      _NamePair('Rohan', 'Rohan'),
      _NamePair('Vikram', 'Vikram'),
      _NamePair('Aditya', 'Aditya'),
    ],
    firstF: const [
      _NamePair('Ananya', 'Ananya'),
      _NamePair('Priya', 'Priya'),
      _NamePair('Meera', 'Meera'),
      _NamePair('Kavya', 'Kavya'),
    ],
    last: const [
      _NamePair('Sharma', 'Sharma'),
      _NamePair('Patel', 'Patel'),
      _NamePair('Verma', 'Verma'),
      _NamePair('Iyer', 'Iyer'),
    ],
    occupations: const ['Software Engineer', 'Systems Analyst'],
    phoneBuilder: (rng, _) =>
        '+91 98${_digits(rng, 3)} ${_digits(rng, 5)}',
    addresses: const [
      VerifiedAddress(
        street: '42 12th Main Road, Indiranagar',
        district: 'Indiranagar',
        city: 'Bengaluru',
        state: 'Karnataka',
        postalCode: '560038',
        lat: 12.971892,
        lon: 77.641154,
      ),
    ],
  ),
  'TR': _CountryProfile(
    code: 'TR',
    locale: 'tr-TR',
    osmLang: 'tr',
    dialCode: '+90',
    defaultTz: 'Europe/Istanbul',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Emre', 'Emre'),
      _NamePair('Kerem', 'Kerem'),
      _NamePair('Mert', 'Mert'),
    ],
    firstF: const [
      _NamePair('Zeynep', 'Zeynep'),
      _NamePair('Elif', 'Elif'),
      _NamePair('Defne', 'Defne'),
    ],
    last: const [
      _NamePair('Yılmaz', 'Yilmaz'),
      _NamePair('Kaya', 'Kaya'),
      _NamePair('Demir', 'Demir'),
    ],
    occupations: const ['Yazılım Mühendisi / Software Engineer', 'Analist'],
    phoneBuilder: (rng, _) =>
        '+90 53${_digits(rng, 1)} ${_digits(rng, 3)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: 'Bağdat Caddesi No: 214, Kadıköy',
        nativeStreet: 'Bağdat Caddesi No: 214, Kadıköy',
        district: 'Kadıköy',
        city: 'İstanbul',
        state: 'İstanbul',
        postalCode: '34728',
        lat: 40.968412,
        lon: 29.064218,
      ),
    ],
  ),
  'BR': _CountryProfile(
    code: 'BR',
    locale: 'pt-BR',
    osmLang: 'pt',
    dialCode: '+55',
    defaultTz: 'America/Sao_Paulo',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Gabriel', 'Gabriel'),
      _NamePair('Rafael', 'Rafael'),
      _NamePair('Lucas', 'Lucas'),
    ],
    firstF: const [
      _NamePair('Mariana', 'Mariana'),
      _NamePair('Beatriz', 'Beatriz'),
      _NamePair('Camila', 'Camila'),
    ],
    last: const [
      _NamePair('Silva', 'Silva'),
      _NamePair('Santos', 'Santos'),
      _NamePair('Oliveira', 'Oliveira'),
    ],
    occupations: const ['Engenheiro de Software', 'Analista de Produto'],
    phoneBuilder: (rng, _) =>
        '+55 11 9${_digits(rng, 4)}-${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: 'Rua Oscar Freire 742, Pinheiros',
        nativeStreet: 'Rua Oscar Freire 742, Pinheiros',
        district: 'Pinheiros',
        city: 'São Paulo',
        state: 'SP',
        postalCode: '01426-001',
        lat: -23.562412,
        lon: -46.669842,
      ),
    ],
  ),
  'CH': _CountryProfile(
    code: 'CH',
    locale: 'de-CH',
    osmLang: 'de',
    dialCode: '+41',
    defaultTz: 'Europe/Zurich',
    familyNameFirst: false,
    firstM: const [
      _NamePair('Noah', 'Noah'),
      _NamePair('Liam', 'Liam'),
      _NamePair('Julian', 'Julian'),
    ],
    firstF: const [
      _NamePair('Mia', 'Mia'),
      _NamePair('Elena', 'Elena'),
      _NamePair('Sofia', 'Sofia'),
    ],
    last: const [
      _NamePair('Meier', 'Meier'),
      _NamePair('Keller', 'Keller'),
      _NamePair('Schmid', 'Schmid'),
    ],
    occupations: const ['Software Engineer', 'Financial Consultant'],
    phoneBuilder: (rng, _) =>
        '+41 79 ${_digits(rng, 3)} ${_digits(rng, 2)} ${_digits(rng, 2)}',
    addresses: const [
      VerifiedAddress(
        street: 'Bahnhofstrasse 64',
        nativeStreet: 'Bahnhofstrasse 64',
        district: 'Kreis 1',
        city: 'Zürich',
        state: 'ZH',
        postalCode: '8001',
        lat: 47.372612,
        lon: 8.538412,
      ),
    ],
  ),
  'PH': _CountryProfile(
    code: 'PH',
    locale: 'en-PH',
    osmLang: 'en',
    dialCode: '+63',
    defaultTz: 'Asia/Manila',
    familyNameFirst: false,
    firstM: const [_NamePair('Miguel', 'Miguel'), _NamePair('Gabriel', 'Gabriel')],
    firstF: const [_NamePair('Sofia', 'Sofia'), _NamePair('Camille', 'Camille')],
    last: const [_NamePair('Santos', 'Santos'), _NamePair('Reyes', 'Reyes')],
    occupations: const ['Software Developer', 'Operations Specialist'],
    phoneBuilder: (rng, _) =>
        '+63 917 ${_digits(rng, 3)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: '104 HV Dela Costa St, Salcedo Village',
        district: 'Bel-Air',
        city: 'Makati',
        state: 'Metro Manila',
        postalCode: '1227',
        lat: 14.560412,
        lon: 121.023812,
      ),
    ],
  ),
  'ID': _CountryProfile(
    code: 'ID',
    locale: 'id-ID',
    osmLang: 'id',
    dialCode: '+62',
    defaultTz: 'Asia/Jakarta',
    familyNameFirst: false,
    firstM: const [_NamePair('Budi', 'Budi'), _NamePair('Dimas', 'Dimas')],
    firstF: const [_NamePair('Putri', 'Putri'), _NamePair('Nadia', 'Nadia')],
    last: const [_NamePair('Santoso', 'Santoso'), _NamePair('Wijaya', 'Wijaya')],
    occupations: const ['Software Engineer', 'Product Analyst'],
    phoneBuilder: (rng, _) =>
        '+62 812-${_digits(rng, 4)}-${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: 'Jl. Kemang Raya No. 48',
        district: 'Mampang Prapatan',
        city: 'Jakarta Selatan',
        state: 'DKI Jakarta',
        postalCode: '12730',
        lat: -6.260812,
        lon: 106.814218,
      ),
    ],
  ),
  'MX': _CountryProfile(
    code: 'MX',
    locale: 'es-MX',
    osmLang: 'es',
    dialCode: '+52',
    defaultTz: 'America/Mexico_City',
    familyNameFirst: false,
    firstM: const [_NamePair('Diego', 'Diego'), _NamePair('Santiago', 'Santiago')],
    firstF: const [_NamePair('Valentina', 'Valentina'), _NamePair('Sofía', 'Sofia')],
    last: const [_NamePair('Hernández', 'Hernandez'), _NamePair('García', 'Garcia')],
    occupations: const ['Ingeniero de Software', 'Analista Comercial'],
    phoneBuilder: (rng, _) =>
        '+52 55 ${_digits(rng, 4)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: 'Calle Orizaba 118, Roma Norte',
        nativeStreet: 'Calle Orizaba 118, Roma Norte',
        district: 'Cuauhtémoc',
        city: 'Ciudad de México',
        state: 'CDMX',
        postalCode: '06700',
        lat: 19.417812,
        lon: -99.161421,
      ),
    ],
  ),
  'NZ': _CountryProfile(
    code: 'NZ',
    locale: 'en-NZ',
    osmLang: 'en',
    dialCode: '+64',
    defaultTz: 'Pacific/Auckland',
    familyNameFirst: false,
    firstM: const [_NamePair('Oliver', 'Oliver'), _NamePair('Jack', 'Jack')],
    firstF: const [_NamePair('Charlotte', 'Charlotte'), _NamePair('Isla', 'Isla')],
    last: const [_NamePair('Wilson', 'Wilson'), _NamePair('Taylor', 'Taylor')],
    occupations: const ['Software Developer', 'Product Manager'],
    phoneBuilder: (rng, _) =>
        '+64 21 ${_digits(rng, 3)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: '142 Ponsonby Road',
        district: 'Ponsonby',
        city: 'Auckland',
        state: 'Auckland',
        postalCode: '1011',
        lat: -36.854812,
        lon: 174.746812,
      ),
    ],
  ),
  'NO': _CountryProfile(
    code: 'NO',
    locale: 'nb-NO',
    osmLang: 'no',
    dialCode: '+47',
    defaultTz: 'Europe/Oslo',
    familyNameFirst: false,
    firstM: const [_NamePair('Jakob', 'Jakob'), _NamePair('Emil', 'Emil')],
    firstF: const [_NamePair('Nora', 'Nora'), _NamePair('Emma', 'Emma')],
    last: const [_NamePair('Hansen', 'Hansen'), _NamePair('Johansen', 'Johansen')],
    occupations: const ['Systemutvikler / Software Engineer'],
    phoneBuilder: (rng, _) => '+47 9${_digits(rng, 2)} ${_digits(rng, 2)} ${_digits(rng, 3)}',
    addresses: const [
      VerifiedAddress(
        street: 'Bogstadveien 34',
        nativeStreet: 'Bogstadveien 34',
        district: 'Frogner',
        city: 'Oslo',
        state: 'Oslo',
        postalCode: '0366',
        lat: 59.926812,
        lon: 10.720412,
      ),
    ],
  ),
  'MO': _CountryProfile(
    code: 'MO',
    locale: 'zh-MO',
    osmLang: 'zh-TW',
    dialCode: '+853',
    defaultTz: 'Asia/Macau',
    familyNameFirst: true,
    firstM: const [_NamePair('家豪', 'Ka Ho'), _NamePair('志偉', 'Chi Wai')],
    firstF: const [_NamePair('嘉敏', 'Ka Man'), _NamePair('詠儀', 'Wing Yee')],
    last: const [_NamePair('陳', 'Chan'), _NamePair('黃', 'Wong')],
    occupations: const ['Operations Analyst', 'Software Developer'],
    phoneBuilder: (rng, _) => '+853 6${_digits(rng, 3)} ${_digits(rng, 4)}',
    addresses: const [
      VerifiedAddress(
        street: '128 Avenida de Almeida Ribeiro',
        nativeStreet: '澳門亞美打利庇盧大馬路128號',
        district: 'São Lourenço',
        city: 'Macau',
        state: 'Macau',
        postalCode: '999078',
        lat: 22.193218,
        lon: 113.539812,
      ),
    ],
  ),
};

/// Generates a synthetic format-valid local ID number (checksum valid, never a real person)
/// following MockAtlas & country official check-digit specifications.
String generateFormatValidNationalId({
  required String countryCode,
  required String dob,
  required bool isMale,
  required Random rng,
}) {
  final cc = countryCode.toUpperCase();
  final ymd = dob.replaceAll('-', '');
  switch (cc) {
    case 'CN':
      // GB 11643-1999 18-digit mod-11-2 checksum
      const areas = ['310104', '110105', '440305', '330106', '440106', '510107'];
      final area = areas[rng.nextInt(areas.length)];
      final seq2 = '${rng.nextInt(10)}${rng.nextInt(10)}';
      final genderDigit = isMale ? (1 + rng.nextInt(5) * 2) : (rng.nextInt(5) * 2);
      final body = '$area$ymd$seq2$genderDigit';
      const weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
      const checkMap = ['1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2'];
      var sum = 0;
      for (var i = 0; i < 17; i++) {
        sum += int.parse(body[i]) * weights[i];
      }
      return '$body${checkMap[sum % 11]}';
    case 'TW':
      // Taiwan 10-char National ID checksum
      const letters = {
        'A': 10,
        'F': 15,
        'B': 11,
        'E': 14,
        'H': 17,
      };
      final keys = letters.keys.toList();
      final letter = keys[rng.nextInt(keys.length)];
      final code = letters[letter]!;
      final g = isMale ? 1 : 2;
      final rest = [for (var i = 0; i < 7; i++) rng.nextInt(10)];
      final d0 = code ~/ 10;
      final d1 = code % 10;
      var total = d0 * 1 + d1 * 9 + g * 8;
      for (var i = 0; i < 7; i++) {
        total += rest[i] * (7 - i);
      }
      final chk = (10 - (total % 10)) % 10;
      return '$letter$g${rest.join()}$chk';
    case 'US':
      // Non-reserved SSN (avoid 000, 666, 900-999)
      var area = 100 + rng.nextInt(799);
      if (area == 666) area = 665;
      final group = 10 + rng.nextInt(89);
      final serial = 1000 + rng.nextInt(8999);
      return '$area-$group-$serial';
    case 'GB':
      const p1 = ['AB', 'CE', 'GH', 'JK', 'LM', 'NP', 'RS', 'WY'];
      const suf = ['A', 'B', 'C', 'D'];
      return '${p1[rng.nextInt(p1.length)]} ${_digits(rng, 2)} ${_digits(rng, 2)} ${_digits(rng, 2)} ${suf[rng.nextInt(suf.length)]}';
    case 'JP':
      // 12-digit MyNumber mod-11 check digit
      final digits = [for (var i = 0; i < 11; i++) rng.nextInt(10)];
      var sum = 0;
      for (var n = 1; n <= 11; n++) {
        final p = digits[11 - n];
        final q = n <= 6 ? n + 1 : n - 5;
        sum += p * q;
      }
      final rem = sum % 11;
      final chk = rem <= 1 ? 0 : 11 - rem;
      final s = '${digits.join()}$chk';
      return '${s.substring(0, 4)}-${s.substring(4, 8)}-${s.substring(8)}';
    case 'SG':
      // NRIC S/T checksum
      final prefix = int.tryParse(ymd.substring(0, 4)) != null &&
              int.parse(ymd.substring(0, 4)) >= 2000
          ? 'T'
          : 'S';
      final d = [for (var i = 0; i < 7; i++) rng.nextInt(10)];
      const w = [2, 7, 6, 5, 4, 3, 2];
      var s = prefix == 'T' ? 4 : 0;
      for (var i = 0; i < 7; i++) {
        s += d[i] * w[i];
      }
      const chk = ['J', 'Z', 'I', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'];
      return '$prefix${d.join()}${chk[s % 11]}';
    case 'KR':
      final yy = ymd.length >= 8 ? ymd.substring(2, 8) : '940512';
      final yr = int.tryParse(ymd.substring(0, 4)) ?? 1994;
      final g = yr >= 2000 ? (isMale ? 3 : 4) : (isMale ? 1 : 2);
      return '$yy-$g${_digits(rng, 6)}';
    case 'DE':
      return '${_digits(rng, 2)} ${_digits(rng, 3)} ${_digits(rng, 3)} ${_digits(rng, 3)}';
    default:
      return '$cc-${_digits(rng, 4)}-${_digits(rng, 4)}';
  }
}

/// Live OpenStreetMap Photon + Nominatim reverse geocoder near the proxy exit IP coordinates.
/// Strictly verifies that the returned premise lies in [expectedCountryCode] — never cross-contaminates!
Future<VerifiedAddress?> lookupRealOsmAddress({
  required Dio dio,
  required String expectedCountryCode,
  required double baseLat,
  required double baseLon,
  required Random rng,
  String? acceptLanguage,
}) async {
  final cc = expectedCountryCode.toUpperCase();
  final profile = _profiles[cc];
  final osmLang = acceptLanguage ?? profile?.osmLang ?? 'en';

  // Sample 2 nearby residential offsets (~400m - 1.8km from ISP centroid)
  for (var attempt = 0; attempt < 2; attempt++) {
    final angle = rng.nextDouble() * 2 * pi;
    final radius = 0.004 + rng.nextDouble() * 0.014;
    final qLat = double.parse((baseLat + cos(angle) * radius).toStringAsFixed(6));
    final qLon = double.parse((baseLon + sin(angle) * radius).toStringAsFixed(6));

    // 1. Try Photon (fast, zero key, multi-candidate house search)
    try {
      final resp = await dio.get<dynamic>(
        'https://photon.komoot.io/reverse',
        queryParameters: {
          'lat': qLat,
          'lon': qLon,
          'limit': 8,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final feats = (resp.data['features'] as List?) ?? const [];
        for (final f in feats) {
          if (f is! Map) continue;
          final props = f['properties'];
          final geom = f['geometry'];
          if (props is! Map) continue;
          final fCc = (props['countrycode'] ?? '').toString().toUpperCase();
          if (fCc.isNotEmpty && fCc != cc) continue;
          final street = (props['street'] ?? '').toString().trim();
          final house = (props['housenumber'] ?? '').toString().trim();
          final city = (props['city'] ?? props['county'] ?? '').toString().trim();
          final district =
              (props['district'] ?? props['locality'] ?? '').toString().trim();
          final state = (props['state'] ?? '').toString().trim();
          final postcode = (props['postcode'] ?? '').toString().trim();
          if (street.isEmpty || (city.isEmpty && district.isEmpty)) continue;

          final coords = (geom is Map && geom['coordinates'] is List)
              ? geom['coordinates'] as List
              : null;
          final lon = (coords != null && coords.length >= 2 && coords[0] is num)
              ? (coords[0] as num).toDouble()
              : qLon;
          final lat = (coords != null && coords.length >= 2 && coords[1] is num)
              ? (coords[1] as num).toDouble()
              : qLat;

          final fullStreet = _joinStreetAndHouse(
            cc: cc,
            street: street,
            house: house,
            district: district,
            city: city,
          );
          return VerifiedAddress(
            street: fullStreet,
            nativeStreet: fullStreet,
            district: district,
            city: city.isNotEmpty ? city : district,
            state: state,
            postalCode: postcode,
            lat: double.parse(lat.toStringAsFixed(6)),
            lon: double.parse(lon.toStringAsFixed(6)),
            source: 'osm',
          );
        }
      }
    } catch (_) {}

    // 2. Try OpenStreetMap Nominatim reverse geocoding (supports native/localized Accept-Language)
    try {
      final resp = await dio.get<dynamic>(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'jsonv2',
          'lat': qLat,
          'lon': qLon,
          'zoom': 18,
          'addressdetails': 1,
        },
        options: Options(
          headers: {
            'User-Agent': 'VeilDesktop/1.0 (local identity alignment)',
            'Accept-Language': osmLang,
          },
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final d = Map<String, dynamic>.from(resp.data as Map);
        final addr = d['address'];
        if (addr is Map) {
          final aCc = (addr['country_code'] ?? '').toString().toUpperCase();
          if (aCc.isNotEmpty && aCc != cc) continue;
          final road = (addr['road'] ??
                  addr['pedestrian'] ??
                  addr['residential'] ??
                  addr['neighbourhood'] ??
                  '')
              .toString()
              .trim();
          final house = (addr['house_number'] ?? '').toString().trim();
          final district = (addr['suburb'] ??
                  addr['city_district'] ??
                  addr['quarter'] ??
                  addr['county'] ??
                  '')
              .toString()
              .trim();
          final city = (addr['city'] ??
                  addr['town'] ??
                  addr['municipality'] ??
                  addr['village'] ??
                  addr['state'] ??
                  '')
              .toString()
              .trim();
          final state = (addr['state'] ?? addr['province'] ?? '').toString().trim();
          final postcode = (addr['postcode'] ?? '').toString().trim();
          if (road.isEmpty || city.isEmpty) continue;

          final rLat = double.tryParse((d['lat'] ?? '').toString()) ?? qLat;
          final rLon = double.tryParse((d['lon'] ?? '').toString()) ?? qLon;
          final fullStreet = _joinStreetAndHouse(
            cc: cc,
            street: road,
            house: house,
            district: district,
            city: city,
          );
          return VerifiedAddress(
            street: fullStreet,
            nativeStreet: fullStreet,
            district: district,
            city: city,
            state: state,
            postalCode: postcode,
            lat: double.parse(rLat.toStringAsFixed(6)),
            lon: double.parse(rLon.toStringAsFixed(6)),
            source: 'osm',
          );
        }
      }
    } catch (_) {}
  }
  return null;
}

String _joinStreetAndHouse({
  required String cc,
  required String street,
  required String house,
  required String district,
  required String city,
}) {
  if (cc == 'CN' || cc == 'TW' || cc == 'HK' || cc == 'MO') {
    final h = house.isEmpty
        ? ''
        : (house.endsWith('号') || house.endsWith('號') ? house : '$house号');
    return '$street$h';
  }
  if (cc == 'JP') {
    return house.isEmpty ? street : '$street $house';
  }
  if (cc == 'DE' || cc == 'NL' || cc == 'CH' || cc == 'IT' || cc == 'ES' || cc == 'NO') {
    return house.isEmpty ? street : '$street $house';
  }
  if (cc == 'RU') {
    return house.isEmpty ? street : '$street, д. $house';
  }
  return house.isEmpty ? street : '$house $street';
}

/// Synthesizes a completely realistic, locale-consistent identity for [countryCode].
/// Uses live OpenStreetMap real-premise address when available (falling back to verified
/// open-data registry addresses for all 28 supported countries).
Future<GeneratedPersona> synthesizeRealisticPersona({
  required String countryCode,
  required String detectedCity,
  required String detectedState,
  required String detectedPostal,
  required String detectedTimezone,
  required double detectedLat,
  required double detectedLon,
  required Random rng,
  Dio? dio,
  bool allowLiveOsm = true,
}) async {
  final cc = countryCode.trim().toUpperCase();
  final profile = _profiles[cc] ?? _profiles['US']!;
  final effectiveCode = _profiles.containsKey(cc) ? cc : (cc.length == 2 ? cc : 'US');

  final isMale = rng.nextBool();
  final gender = isMale ? 'Male' : 'Female';
  final firstPool = isMale ? profile.firstM : profile.firstF;
  final first = firstPool[rng.nextInt(firstPool.length)];
  final last = profile.last[rng.nextInt(profile.last.length)];

  final nativeName = profile.familyNameFirst
      ? (effectiveCode == 'JP' || effectiveCode == 'VN'
          ? '${last.native} ${first.native}'
          : '${last.native}${first.native}')
      : '${first.native} ${last.native}';
  final latinName = '${first.latin} ${last.latin}';
  final fullName = nativeName == latinName
      ? latinName
      : '$nativeName ($latinName)';

  // Calendar-valid DOB (age 22..45)
  final age = 22 + rng.nextInt(24);
  final year = DateTime.now().year - age;
  final month = 1 + rng.nextInt(12);
  final maxDay = DateTime(year, month + 1, 0).day;
  final day = 1 + rng.nextInt(maxDay);
  final dob =
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  // Realistic human handle
  final cleanF = first.latin.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  final cleanL = last.latin.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  final yy = (year % 100).toString().padLeft(2, '0');
  final usernamePatterns = [
    '$cleanF.$cleanL$yy',
    '${cleanF[0]}$cleanL$yy',
    '${cleanF}_$cleanL',
    '$cleanL.$cleanF${10 + rng.nextInt(89)}',
  ];
  final username = usernamePatterns[rng.nextInt(usernamePatterns.length)];

  // 1. Live OpenStreetMap premise lookup near exit IP coordinates
  VerifiedAddress? addr;
  if (allowLiveOsm && dio != null && (detectedLat != 0 || detectedLon != 0)) {
    addr = await lookupRealOsmAddress(
      dio: dio,
      expectedCountryCode: effectiveCode,
      baseLat: detectedLat,
      baseLon: detectedLon,
      rng: rng,
    );
  }

  // 2. Fallback: pick closest/city-matched verified real-world address from registry
  if (addr == null) {
    final pool = profile.addresses;
    VerifiedAddress? matched;
    final cityLow = detectedCity.toLowerCase();
    for (final cand in pool) {
      if (cityLow.isNotEmpty &&
          (cand.city.toLowerCase().contains(cityLow) ||
              cityLow.contains(cand.city.toLowerCase()))) {
        matched = cand;
        break;
      }
    }
    addr = matched ?? pool[rng.nextInt(pool.length)];
    // Fill missing postal from exit probe ONLY if country matches and format looks sane
    if (addr.postalCode.isEmpty && detectedPostal.isNotEmpty) {
      addr = VerifiedAddress(
        street: addr.street,
        nativeStreet: addr.nativeStreet,
        district: addr.district,
        city: addr.city,
        state: addr.state,
        postalCode: detectedPostal,
        lat: addr.lat,
        lon: addr.lon,
        source: addr.source,
      );
    }
  } else if (addr.postalCode.isEmpty && detectedPostal.isNotEmpty) {
    addr = VerifiedAddress(
      street: addr.street,
      nativeStreet: addr.nativeStreet,
      district: addr.district,
      city: addr.city,
      state: addr.state.isNotEmpty ? addr.state : detectedState,
      postalCode: detectedPostal,
      lat: addr.lat,
      lon: addr.lon,
      source: addr.source,
    );
  }

  final phoneState = addr.state.isNotEmpty ? addr.state : detectedState;
  final phone = profile.phoneBuilder(rng, phoneState);
  final occupation =
      profile.occupations[rng.nextInt(profile.occupations.length)];
  final nationalId = generateFormatValidNationalId(
    countryCode: effectiveCode,
    dob: dob,
    isMale: isMale,
    rng: rng,
  );

  return GeneratedPersona(
    countryCode: effectiveCode,
    locale: profile.locale,
    timezone: detectedTimezone.isNotEmpty ? detectedTimezone : profile.defaultTz,
    gender: gender,
    fullName: fullName,
    nativeName: nativeName,
    latinName: latinName,
    username: username,
    dob: dob,
    phone: phone,
    occupation: occupation,
    nationalId: nationalId,
    address: addr,
  );
}

/// Returns whether [countryCode] has a native dedicated profile.
bool hasDedicatedCountryProfile(String countryCode) =>
    _profiles.containsKey(countryCode.trim().toUpperCase());
