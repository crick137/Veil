import 'package:flutter/foundation.dart' show clampDouble, listEquals;
import 'package:flutter/widgets.dart';
import 'package:prism_ui/hct/hct.dart';
import 'package:prism_ui/hct/tonal_palette.dart';
import 'package:prism_ui/theme_data.dart';

enum ColorStyle {
  vivid,
  tinted,
  soft,
  monochrome;
}

/// `.agents/surfaces.md` explains why each role this replaces leaves
/// Material's value.
ColorScheme seededColorScheme({
  required Color seedColor,
  required Brightness brightness,
  ColorStyle style = ColorStyle.vivid,
}) {
  final dark = brightness == Brightness.dark;
  if (dark) {
    const primary = Color(0xFFFAFAFA);
    const onPrimary = Color(0xFF09090B);
    return ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: onPrimary,
      glyphFills: GlyphFills(
        (tone) => switch (tone) {
          GlyphTone.connection => (const Color(0xFF27272F), const Color(0xFFFAFAFA)),
          GlyphTone.data => (const Color(0xFF222229), const Color(0xFFE4E4E7)),
          GlyphTone.settings => (const Color(0xFF1D1D23), const Color(0xFFD4D4D8)),
          GlyphTone.system => (const Color(0xFF18181D), const Color(0xFFA1A1AA)),
        },
      ),
      primaryContainer: const Color(0xFF23232A),
      onPrimaryContainer: const Color(0xFFF4F4F5),
      primaryFixed: const Color(0xFFE4E4E7),
      secondary: const Color(0xFFA1A1AA),
      secondaryContainer: const Color(0xFF1B1B20),
      onSecondaryContainer: const Color(0xFFE4E4E7),
      tertiary: const Color(0xFF71717A),
      tertiaryContainer: const Color(0xFF18181D),
      onTertiaryContainer: const Color(0xFFD4D4D8),
      error: const Color(0xFFEF4444),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFF2C1215),
      onErrorContainer: const Color(0xFFFCA5A5),
      outline: const Color(0xFF3A3A44),
      outlineVariant: const Color(0xFF222228),
      surface: const Color(0xFF09090B),
      onSurface: const Color(0xFFF4F4F5),
      onSurfaceVariant: const Color(0xFF8E8E98),
      surfaceBright: const Color(0xFF1C1C22),
      surfaceContainerLowest: const Color(0xFF0C0C0F),
      surfaceContainerLow: const Color(0xFF0E0E11),
      surfaceContainer: const Color(0xFF111114),
      surfaceContainerHigh: const Color(0xFF18181D),
      surfaceContainerHighest: const Color(0xFF222229),
      inverseSurface: const Color(0xFFF4F4F5),
      onInverseSurface: const Color(0xFF09090B),
      inversePrimary: const Color(0xFF18181B),
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      statusFills: const StatusFills(
        success: Color(0xFF0E2417),
        onSuccess: Color(0xFF4ADE80),
        warning: Color(0xFF28200D),
        onWarning: Color(0xFFFACC15),
        error: Color(0xFF2C1215),
        onError: Color(0xFFF87171),
      ),
    );
  }
  const primary = Color(0xFF111113);
  const onPrimary = Color(0xFFFFFFFF);
  return ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    glyphFills: GlyphFills(
      (tone) => switch (tone) {
        GlyphTone.connection => (const Color(0xFF18181B), const Color(0xFFFFFFFF)),
        GlyphTone.data => (const Color(0xFF27272A), const Color(0xFFFFFFFF)),
        GlyphTone.settings => (const Color(0xFFE4E4E7), const Color(0xFF18181B)),
        GlyphTone.system => (const Color(0xFFF4F4F5), const Color(0xFF3F3F46)),
      },
    ),
    primaryContainer: const Color(0xFFE4E4E7),
    onPrimaryContainer: const Color(0xFF111113),
    primaryFixed: const Color(0xFF27272A),
    secondary: const Color(0xFF52525B),
    secondaryContainer: const Color(0xFFF4F4F5),
    onSecondaryContainer: const Color(0xFF18181B),
    tertiary: const Color(0xFF71717A),
    tertiaryContainer: const Color(0xFFECECEF),
    onTertiaryContainer: const Color(0xFF27272A),
    error: const Color(0xFFDC2626),
    onError: const Color(0xFFFFFFFF),
    errorContainer: const Color(0xFFFEE2E2),
    onErrorContainer: const Color(0xFF991B1B),
    outline: const Color(0xFFA1A1AA),
    outlineVariant: const Color(0xFFE4E4E7),
    surface: const Color(0xFFFFFFFF),
    onSurface: const Color(0xFF09090B),
    onSurfaceVariant: const Color(0xFF6E6E77),
    surfaceBright: const Color(0xFFFFFFFF),
    surfaceContainerLowest: const Color(0xFFFAFAFA),
    surfaceContainerLow: const Color(0xFFFAFAFA),
    surfaceContainer: const Color(0xFFF7F7F8),
    surfaceContainerHigh: const Color(0xFFF0F0F2),
    surfaceContainerHighest: const Color(0xFFE5E5EA),
    inverseSurface: const Color(0xFF111113),
    onInverseSurface: const Color(0xFFFAFAFA),
    inversePrimary: const Color(0xFFFAFAFA),
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    statusFills: const StatusFills(
      success: Color(0xFF16A34A),
      onSuccess: Color(0xFFFFFFFF),
      warning: Color(0xFFD97706),
      onWarning: Color(0xFFFFFFFF),
      error: Color(0xFFDC2626),
      onError: Color(0xFFFFFFFF),
    ),
  );
}

/// The color role a glyph badge takes its plate from.
enum GlyphTone { connection, data, settings, system }

typedef GlyphFill = (Color, Color);

/// A plate and the ink on it for each [GlyphTone].
@immutable
class GlyphFills {
  GlyphFills(GlyphFill Function(GlyphTone tone) fill)
    : _fills = [for (final tone in GlyphTone.values) fill(tone)];

  final List<GlyphFill> _fills;

  GlyphFill of(GlyphTone tone) => _fills[tone.index];

  static GlyphFills lerp(GlyphFills a, GlyphFills b, double t) {
    if (identical(a, b)) return a;
    return GlyphFills((tone) {
      final (plate, ink) = a.of(tone);
      final (toPlate, toInk) = b.of(tone);
      return (Color.lerp(plate, toPlate, t)!, Color.lerp(ink, toInk, t)!);
    });
  }

  @override
  bool operator ==(Object other) =>
      other is GlyphFills && listEquals(other._fills, _fills);

  @override
  int get hashCode => Object.hashAll(_fills);
}

const _minAccentTone = 35.0;

const _maxAccentTone = 60.0;

const _darkAccentLift = 3.0;

const _minDarkAccentTone = 50.0;

const _maxDarkAccentTone = 75.0;

typedef _Accent = ({Color primary, Color onPrimary});

_Accent _accent(Color seedColor, Hct seed, bool dark) {
  final tone = dark
      ? clampDouble(
          seed.tone + _darkAccentLift,
          _minDarkAccentTone,
          _maxDarkAccentTone,
        )
      : clampDouble(seed.tone, _minAccentTone, _maxAccentTone);
  return (
    primary: tone == seed.tone
        ? seedColor
        : Color(Hct.from(seed.hue, seed.chroma, tone).toInt()),
    onPrimary: tone <= _maxAccentTone
        ? Colors.white
        : Color(TonalPalette.of(seed.hue, seed.chroma).get(10)),
  );
}

/// The solid fill of each status and the content on it, built as the scheme's
/// [ColorStyle] builds its primary.
@immutable
class StatusFills {
  const StatusFills({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
  });

  factory StatusFills.vivid(Brightness brightness) =>
      brightness == Brightness.dark ? _vividDarkFills : _vividLightFills;

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color error;
  final Color onError;

  static StatusFills lerp(StatusFills a, StatusFills b, double t) =>
      identical(a, b)
      ? a
      : StatusFills(
          success: Color.lerp(a.success, b.success, t)!,
          onSuccess: Color.lerp(a.onSuccess, b.onSuccess, t)!,
          warning: Color.lerp(a.warning, b.warning, t)!,
          onWarning: Color.lerp(a.onWarning, b.onWarning, t)!,
          error: Color.lerp(a.error, b.error, t)!,
          onError: Color.lerp(a.onError, b.onError, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is StatusFills &&
      other.success == success &&
      other.onSuccess == onSuccess &&
      other.warning == warning &&
      other.onWarning == onWarning &&
      other.error == error &&
      other.onError == onError;

  @override
  int get hashCode =>
      Object.hash(success, onSuccess, warning, onWarning, error, onError);
}

StatusFills _vividFills(bool dark) {
  _Accent of(int seed) => _accent(Color(seed), Hct.fromInt(seed), dark);
  // iOS 27's systemGreen, systemOrange and systemRed.
  final success = of(0xFF34C759);
  final warning = of(0xFFFF8D28);
  final error = of(0xFFFF383C);
  return StatusFills(
    success: success.primary,
    onSuccess: success.onPrimary,
    warning: warning.primary,
    onWarning: warning.onPrimary,
    error: error.primary,
    onError: error.onPrimary,
  );
}

final _vividLightFills = _vividFills(false);

final _vividDarkFills = _vividFills(true);

extension ColorExtension on Color {
  Color get opacity80 {
    return withValues(alpha: 0.8);
  }

  Color get opacity60 {
    return withValues(alpha: 0.6);
  }

  Color get opacity50 {
    return withValues(alpha: 0.5);
  }

  Color get opacity38 {
    return withValues(alpha: 0.38);
  }

  Color get opacity30 {
    return withValues(alpha: 0.3);
  }

  Color get opacity12 {
    return withValues(alpha: 0.12);
  }

  Color get opacity15 {
    return withValues(alpha: 0.15);
  }

  Color get opacity10 {
    return withValues(alpha: 0.1);
  }

  Color get opacity0 {
    return withValues(alpha: 0);
  }

  double get tone => Hct.fromInt(toARGB32()).tone;

  Color shiftTone(double delta) {
    final hct = Hct.fromInt(toARGB32());
    return Color(
      Hct.from(
        hct.hue,
        hct.chroma,
        clampDouble(hct.tone + delta, 0, 100),
      ).toInt(),
    );
  }

  String get hex {
    final value = toARGB32();
    final red = (value >> 16) & 0xFF;
    final green = (value >> 8) & 0xFF;
    final blue = value & 0xFF;
    return '#${red.toRadixString(16).padLeft(2, '0')}'
            '${green.toRadixString(16).padLeft(2, '0')}'
            '${blue.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }
}

extension ColorSchemeExtension on ColorScheme {
  ColorScheme toPureBlack(bool isPureBlack) {
    if (!isPureBlack || brightness != Brightness.dark) {
      return this;
    }
    final shift = surface.tone;
    Color lower(Color color) => color.shiftTone(-shift);

    return copyWith(
      surface: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: lower(surfaceContainerLow),
      surfaceContainer: lower(surfaceContainer),
      surfaceContainerHigh: lower(surfaceContainerHigh),
      surfaceContainerHighest: lower(surfaceContainerHighest),
      surfaceBright: lower(surfaceBright),
    );
  }

  /// How far iOS 27 dims behind a sheet, as far as behind an alert.
  Color get modalScrim => alertScrim;

  /// How far iOS 27 dims behind an alert.
  Color get alertScrim =>
      scrim.withValues(alpha: brightness == Brightness.dark ? 0.48 : 0.2);

  /// iOS 27's systemRed, which an alert's destructive action takes.
  Color get destructive =>
      Color(brightness == Brightness.dark ? 0xFFFF4245 : 0xFFFF383C);

  Color get success => brightness == Brightness.dark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF16A34A);

  Color get successFill => statusFills.success;

  Color get onSuccessFill => statusFills.onSuccess;

  Color get successContainer => brightness == Brightness.dark
      ? const Color(0xFF0E2417)
      : const Color(0xFFDCFCE7);

  Color get onSuccessContainer => brightness == Brightness.dark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF166534);

  Color get warning => brightness == Brightness.dark
      ? const Color(0xFFFACC15)
      : const Color(0xFFD97706);

  Color get warningFill => statusFills.warning;

  Color get onWarningFill => statusFills.onWarning;

  Color get warningContainer => brightness == Brightness.dark
      ? const Color(0xFF28200D)
      : const Color(0xFFFEF3C7);

  Color get onWarningContainer => brightness == Brightness.dark
      ? const Color(0xFFFDE047)
      : const Color(0xFF92400E);

  Color get errorFill => statusFills.error;

  Color get onErrorFill => statusFills.onError;
}
