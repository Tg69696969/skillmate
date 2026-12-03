import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// SkillMate дизайны систем: өнгө, зай, радиус, фонт нэг газраас удирдагдана.

/// Брэндийн тогтмол өнгө (light / dark хоёуланд ижил)
class C {
  C._();
  static const primary = Color(0xFF693DE2); // electric violet
  static const primaryLight = Color(0xFFB49AFF);
  static const primaryDeep = Color(0xFF4A14C9);
  static const mint = Color(0xFFD0F982);
  static const cyan = Color(0xFF22C7E8);
  static const amber = Color(0xFFFFB020);
  static const error = Color(0xFFF0436B);

  /// Үндсэн товч, идэвхтэй навигаци
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB49AFF), Color(0xFF5B2BE8)],
  );

  /// Зөвхөн хамгийн чухал газар (онцлох карт, профайлын баннер, splash)
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF201838), Color(0xFF5B2BE8), Color(0xFF8256EF)],
    stops: [0.0, 0.62, 1.0],
  );
}

/// Зайн систем (4pt сүлжээ)
class S {
  S._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

/// Булангийн радиус
class R {
  R._();
  static const field = 18.0;
  static const button = 18.0;
  static const tile = 20.0;
  static const card = 24.0;
  static const sheet = 28.0;
}

class Tint {
  final Color bg, fg;
  const Tint(this.bg, this.fg);
}

/// Light / dark горимд өөр өөр өнгөнүүд
@immutable
class Pal extends ThemeExtension<Pal> {
  final Color bg, surface, surface2, text, muted, border, tint, onTint;
  final Color mintBg, mintFg, amberBg, amberFg, roseBg, roseFg, skyBg, skyFg;

  const Pal({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.text,
    required this.muted,
    required this.border,
    required this.tint,
    required this.onTint,
    required this.mintBg,
    required this.mintFg,
    required this.amberBg,
    required this.amberFg,
    required this.roseBg,
    required this.roseFg,
    required this.skyBg,
    required this.skyFg,
  });

  static const light = Pal(
    bg: Color(0xFFF5F4FA),
    surface: Colors.white,
    surface2: Color(0xFFF0ECFF),
    text: Color(0xFF19152D),
    muted: Color(0xFF686579),
    border: Color(0xFFE6E3EF),
    tint: Color(0xFFEDE8FF),
    onTint: Color(0xFF5B21D6),
    mintBg: Color(0xFFD5FBEF),
    mintFg: Color(0xFF0B8F72),
    amberBg: Color(0xFFFFF0D2),
    amberFg: Color(0xFF9A6200),
    roseBg: Color(0xFFFFE3EA),
    roseFg: Color(0xFFC21F48),
    skyBg: Color(0xFFD9F4FC),
    skyFg: Color(0xFF0A7E9C),
  );

  static const dark = Pal(
    bg: Color(0xFF100D1B),
    surface: Color(0xFF211B31),
    surface2: Color(0xFF30243F),
    text: Color(0xFFF5F2FF),
    muted: Color(0xFFB8AEC9),
    border: Color(0xFF392C4B),
    tint: Color(0xFF39275C),
    onTint: Color(0xFFC4B2FF),
    mintBg: Color(0xFF0F3B33),
    mintFg: Color(0xFF5BE9C3),
    amberBg: Color(0xFF3B2C0A),
    amberFg: Color(0xFFFFC857),
    roseBg: Color(0xFF3D1220),
    roseFg: Color(0xFFFF8FA9),
    skyBg: Color(0xFF0E3340),
    skyFg: Color(0xFF6FD9F2),
  );

  /// Ангилал / трэнд хавтангуудад ээлжлэн хэрэглэх өнгөнүүд
  List<Tint> get tints => [
        Tint(tint, onTint),
        Tint(mintBg, mintFg),
        Tint(skyBg, skyFg),
        Tint(amberBg, amberFg),
      ];

  @override
  Pal copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? text,
    Color? muted,
    Color? border,
    Color? tint,
    Color? onTint,
    Color? mintBg,
    Color? mintFg,
    Color? amberBg,
    Color? amberFg,
    Color? roseBg,
    Color? roseFg,
    Color? skyBg,
    Color? skyFg,
  }) =>
      Pal(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surface2: surface2 ?? this.surface2,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        border: border ?? this.border,
        tint: tint ?? this.tint,
        onTint: onTint ?? this.onTint,
        mintBg: mintBg ?? this.mintBg,
        mintFg: mintFg ?? this.mintFg,
        amberBg: amberBg ?? this.amberBg,
        amberFg: amberFg ?? this.amberFg,
        roseBg: roseBg ?? this.roseBg,
        roseFg: roseFg ?? this.roseFg,
        skyBg: skyBg ?? this.skyBg,
        skyFg: skyFg ?? this.skyFg,
      );

  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) {
    if (other is! Pal) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Pal(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surface2: l(surface2, other.surface2),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      border: l(border, other.border),
      tint: l(tint, other.tint),
      onTint: l(onTint, other.onTint),
      mintBg: l(mintBg, other.mintBg),
      mintFg: l(mintFg, other.mintFg),
      amberBg: l(amberBg, other.amberBg),
      amberFg: l(amberFg, other.amberFg),
      roseBg: l(roseBg, other.roseBg),
      roseFg: l(roseFg, other.roseFg),
      skyBg: l(skyBg, other.skyBg),
      skyFg: l(skyFg, other.skyFg),
    );
  }
}

extension PalContext on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>() ?? Pal.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Брэндийн гол өнгө (dark горимд арай цайвар)
  Color get accent => Theme.of(this).colorScheme.primary;
}

/// Фонтын систем: Manrope. Бүх текст эндээс гарна.
extension TypeContext on BuildContext {
  TextStyle _t(double size, FontWeight w,
          {Color? color, double? height, double? spacing}) =>
      GoogleFonts.manrope(
          fontSize: size,
          fontWeight: w,
          color: color ?? pal.text,
          height: height,
          letterSpacing: spacing);

  TextStyle get tDisplay =>
      _t(28, FontWeight.w800, height: 1.15, spacing: -0.6);
  TextStyle get tTitle => _t(22, FontWeight.w800, height: 1.2, spacing: -0.3);
  TextStyle get tHeading => _t(16.5, FontWeight.w800, height: 1.25);
  TextStyle get tBody => _t(14.5, FontWeight.w500, height: 1.4);
  TextStyle get tSmall =>
      _t(13, FontWeight.w500, color: pal.muted, height: 1.35);
  TextStyle get tLabel => _t(12.5, FontWeight.w700, color: pal.muted);
}

/// Өндөрсөн картуудын зөөлөн сүүдэр (dark горимд байхгүй)
List<BoxShadow> softShadow(BuildContext context) => context.isDark
    ? const []
    : const [
        BoxShadow(
            color: Color(0x1A5B2BE8), blurRadius: 28, offset: Offset(0, 10))
      ];

ThemeData buildTheme(
    [Brightness brightness = Brightness.light,
    Color selectedAccent = C.primary]) {
  final dark = brightness == Brightness.dark;
  final pal = dark ? Pal.dark : Pal.light;
  final accent =
      dark ? Color.lerp(selectedAccent, Colors.white, .42)! : selectedAccent;
  final scheme =
      ColorScheme.fromSeed(seedColor: selectedAccent, brightness: brightness)
          .copyWith(
    primary: accent,
    onPrimary: dark ? const Color(0xFF100D1B) : Colors.white,
    secondary: C.mint,
    error: C.error,
    surface: pal.surface,
    onSurface: pal.text,
    outline: pal.border,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: pal.bg,
    extensions: [pal],
  );
  OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(R.field),
      borderSide: BorderSide(color: c, width: w));
  final shape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.button));
  final btnText =
      GoogleFonts.manrope(fontWeight: FontWeight.w800, fontSize: 15);

  return base.copyWith(
    textTheme: GoogleFonts.manropeTextTheme(base.textTheme)
        .apply(bodyColor: pal.text, displayColor: pal.text),
    appBarTheme: AppBarTheme(
      backgroundColor: pal.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: pal.text,
      titleTextStyle: GoogleFonts.manrope(
          fontSize: 19, fontWeight: FontWeight.w800, color: pal.text),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: pal.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: b(pal.border),
      enabledBorder: b(pal.border),
      focusedBorder: b(accent, 1.8),
      errorBorder: b(C.error),
      focusedErrorBorder: b(C.error, 1.8),
      hintStyle:
          GoogleFonts.manrope(color: pal.muted, fontWeight: FontWeight.w500),
      labelStyle:
          GoogleFonts.manrope(color: pal.muted, fontWeight: FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: shape,
        backgroundColor: accent,
        foregroundColor: Colors.white,
        textStyle: btnText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: shape,
        foregroundColor: pal.text,
        side: BorderSide(color: pal.border, width: 1.4),
        textStyle: btnText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        textStyle:
            GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: pal.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: pal.border,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(R.sheet))),
      clipBehavior: Clip.antiAlias,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : pal.muted),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : pal.border),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    dividerTheme: DividerThemeData(color: pal.border, thickness: 1, space: 1),
    popupMenuTheme: PopupMenuThemeData(
      color: pal.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: GoogleFonts.manrope(
          color: pal.text, fontWeight: FontWeight.w600, fontSize: 14),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
  );
}
