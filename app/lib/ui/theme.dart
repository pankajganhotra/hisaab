// Hisaab v2 design tokens (TVC-150). Drop-in for app/lib/ui/theme.dart.
// Fonts: bundle Fraunces (variable, OFL) and Inter (OFL) under assets/fonts
// and declare families 'Fraunces' and 'Inter' in pubspec.yaml.
import 'package:material_ui/material_ui.dart';

/// The 6 named colours plus derived tints, light and dark.
@immutable
class HisaabColors extends ThemeExtension<HisaabColors> {
  const HisaabColors({
    required this.gain,
    required this.loss,
    required this.due,
    required this.dueWash,
    required this.rule,
    required this.neelWash,
    required this.neelDeep,
    required this.ramp,
  });

  final Color gain, loss, due, dueWash, rule, neelWash, neelDeep;

  /// Seven class colours for the stacked bar and dots only.
  final List<Color> ramp;

  static const light = HisaabColors(
    gain: Color(0xFF17703F),
    loss: Color(0xFFB3261E),
    due: Color(0xFF8A5200),
    dueWash: Color(0xFFFBF1E1),
    rule: Color(0xFFDCDED9),
    neelWash: Color(0xFFE9E9F7),
    neelDeep: Color(0xFF262886),
    ramp: [
      Color(0xFF3A3DB0), Color(0xFF5A5DC4), Color(0xFF7B7ED3), Color(0xFF9EA0E0),
      Color(0xFFC0C1EC), Color(0xFF8A9099), Color(0xFFBCC0C6),
    ],
  );
  static const dark = HisaabColors(
    gain: Color(0xFF62C98E),
    loss: Color(0xFFFF8A7F),
    due: Color(0xFFF2B45C),
    dueWash: Color(0xFF2E2414),
    rule: Color(0xFF2B3038),
    neelWash: Color(0xFF23264A),
    neelDeep: Color(0xFFC9CBFF),
    ramp: [
      Color(0xFFABAEFF), Color(0xFF8A8DE6), Color(0xFF6C6FC9), Color(0xFF5154A6),
      Color(0xFF3C3E7D), Color(0xFFA3A9B3), Color(0xFF5F656E),
    ],
  );

  @override
  HisaabColors copyWith() => this;

  @override
  HisaabColors lerp(HisaabColors? other, double t) => other == null
      ? this
      : HisaabColors(
          gain: Color.lerp(gain, other.gain, t)!,
          loss: Color.lerp(loss, other.loss, t)!,
          due: Color.lerp(due, other.due, t)!,
          dueWash: Color.lerp(dueWash, other.dueWash, t)!,
          rule: Color.lerp(rule, other.rule, t)!,
          neelWash: Color.lerp(neelWash, other.neelWash, t)!,
          neelDeep: Color.lerp(neelDeep, other.neelDeep, t)!,
          ramp: [for (var i = 0; i < ramp.length; i++) Color.lerp(ramp[i], other.ramp[i], t)!],
        );
}

/// Spacing (4 dp grid), radii and fixed sizes, in dp.
abstract final class HisaabSize {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;
  static const gutter = 20.0, sectionGap = 32.0, rowMin = 56.0, touch = 48.0, button = 56.0;
  static const rInput = 10.0, rCard = 16.0, rSheet = 32.0, rFab = 18.0;
  static const topBar = 56.0, navBar = 80.0, tabBar = 48.0, tabIndicator = 3.0;
  // The double rule under the net worth total: two 2 dp Neel lines, 3 dp apart.
  static const doubleRuleLine = 2.0, doubleRuleGap = 3.0;
}

const _tnum = [FontFeature.tabularFigures(), FontFeature.liningFigures()];

TextTheme _text(Color ink) {
  TextStyle d(double size, double line, double track, [double opsz = 144]) => TextStyle(
    fontFamily: 'Fraunces',
    fontVariations: [FontVariation('opsz', opsz), const FontVariation('wght', 500)],
    fontSize: size,
    height: line / size,
    letterSpacing: size * track,
    color: ink,
    fontFeatures: _tnum,
  );
  TextStyle u(double size, double line, FontWeight w) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    height: line / size,
    fontWeight: w,
    color: ink,
    fontFeatures: _tnum,
  );
  // Every slot is 16 sp or larger (mobile standard). Quieter text uses
  // onSurfaceVariant, never a smaller size.
  return TextTheme(
    displayLarge: d(56, 64, -0.02), // Home total, Plan safe-to-spend
    displayMedium: d(48, 56, -0.02),
    displaySmall: d(44, 52, -0.02), // Portfolio check hero
    headlineLarge: d(36, 42, -0.01, 48),
    headlineMedium: d(32, 38, -0.01, 48), // flow page titles
    headlineSmall: d(28, 34, -0.01, 48), // top bar titles, overlap %
    titleLarge: u(20, 28, FontWeight.w600), // section heads
    titleMedium: u(18, 26, FontWeight.w600),
    titleSmall: u(16, 24, FontWeight.w600),
    bodyLarge: u(17, 27, FontWeight.w400), // lead text, ledger rows
    bodyMedium: u(16, 24, FontWeight.w400),
    bodySmall: u(16, 24, FontWeight.w400),
    labelLarge: u(16, 20, FontWeight.w500), // tabs, chips, buttons
    labelMedium: u(16, 20, FontWeight.w500),
    labelSmall: u(16, 20, FontWeight.w500),
  );
}

ThemeData hisaabTheme(Brightness b) {
  final light = b == Brightness.light;
  final scheme = light
      ? const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF3A3DB0), // Neel
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFE9E9F7), // Neel wash
          onPrimaryContainer: Color(0xFF3A3DB0),
          secondary: Color(0xFF161A21),
          onSecondary: Color(0xFFF4F5F2),
          error: Color(0xFFB3261E), // Loss
          onError: Color(0xFFFFFFFF),
          errorContainer: Color(0xFFFBE9E7),
          onErrorContainer: Color(0xFFB3261E),
          surface: Color(0xFFF4F5F2), // Chalk
          onSurface: Color(0xFF161A21), // Ink
          onSurfaceVariant: Color(0xFF545A64), // Slate
          surfaceContainerLowest: Color(0xFFFFFFFF), // Paper
          surfaceContainerLow: Color(0xFFFFFFFF),
          surfaceContainer: Color(0xFFFFFFFF),
          outline: Color(0xFF545A64),
          outlineVariant: Color(0xFFDCDED9), // Rule
        )
      : const ColorScheme(
          brightness: Brightness.dark,
          primary: Color(0xFFABAEFF),
          onPrimary: Color(0xFF101317),
          primaryContainer: Color(0xFF23264A),
          onPrimaryContainer: Color(0xFFABAEFF),
          secondary: Color(0xFFECEDEF),
          onSecondary: Color(0xFF101317),
          error: Color(0xFFFF8A7F),
          onError: Color(0xFF101317),
          errorContainer: Color(0xFF3A1D1B),
          onErrorContainer: Color(0xFFFF8A7F),
          surface: Color(0xFF101317),
          onSurface: Color(0xFFECEDEF),
          onSurfaceVariant: Color(0xFFA3A9B3),
          surfaceContainerLowest: Color(0xFF181C22),
          surfaceContainerLow: Color(0xFF181C22),
          surfaceContainer: Color(0xFF181C22),
          outline: Color(0xFFA3A9B3),
          outlineVariant: Color(0xFF2B3038),
        );
  final text = _text(scheme.onSurface);
  final cardShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(HisaabSize.rCard));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text,
    extensions: [light ? HisaabColors.light : HisaabColors.dark],
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: HisaabSize.topBar,
      titleTextStyle: text.headlineSmall,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(HisaabSize.button),
        shape: const StadiumBorder(),
        textStyle: text.labelLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(HisaabSize.touch, HisaabSize.touch),
        foregroundColor: scheme.onSurface,
        textStyle: text.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabSize.rInput),
        borderSide: BorderSide(color: scheme.outline, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabSize.rInput),
        borderSide: BorderSide(color: scheme.outline, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabSize.rInput),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabSize.rInput),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      helperMaxLines: 3,
      errorMaxLines: 3,
      helperStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      errorStyle: text.bodyMedium?.copyWith(color: scheme.error, fontWeight: FontWeight.w500),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: scheme.surfaceContainerLowest,
      selectedColor: scheme.onSurface,
      labelStyle: text.labelLarge,
      secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.surface),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      unselectedLabelStyle: text.labelLarge,
      labelColor: scheme.onSurface,
      unselectedLabelColor: scheme.onSurfaceVariant,
      indicatorColor: scheme.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: scheme.outlineVariant,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: HisaabSize.navBar,
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: light ? 4 : 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HisaabSize.rFab)),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      shape: cardShape,
      margin: EdgeInsets.zero,
    ),
  );
}
