// Design tokens: near-black ground, one brass accent, plain Inter figures.
import 'package:material_ui/material_ui.dart';

/// The visible name. The Android label in AndroidManifest.xml must match.
const appName = 'Kept Money';

@immutable
class HisaabColors extends ThemeExtension<HisaabColors> {
  const HisaabColors({
    required this.gain,
    required this.loss,
    required this.rule,
    required this.accentWash,
    required this.ramp,
  });

  final Color gain, loss, rule, accentWash;

  /// Asset class colours, largest class first: brass to bronze, then greys.
  final List<Color> ramp;

  static const light = HisaabColors(
    gain: Color(0xFF17703F),
    loss: Color(0xFFB3261E),
    rule: Color(0xFFE3E3E6),
    accentWash: Color(0xFFF1E8D8),
    ramp: [
      Color(0xFF5E4213), Color(0xFF83602A), Color(0xFFA9834A), Color(0xFFC7A876),
      Color(0xFFDDCBA8), Color(0xFF7C7C82), Color(0xFFB4B4B9),
    ],
  );
  static const dark = HisaabColors(
    gain: Color(0xFF7BD3A0),
    loss: Color(0xFFFF8F80),
    rule: Color(0xFF262629),
    accentWash: Color(0xFF2A2419),
    ramp: [
      Color(0xFFF0D5A8), Color(0xFFCFAB74), Color(0xFFA88552), Color(0xFF82663D),
      Color(0xFF604B2D), Color(0xFF9A9A9F), Color(0xFF5E5E64),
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
          rule: Color.lerp(rule, other.rule, t)!,
          accentWash: Color.lerp(accentWash, other.accentWash, t)!,
          ramp: [for (var i = 0; i < ramp.length; i++) Color.lerp(ramp[i], other.ramp[i], t)!],
        );
}

/// Spacing (4 dp grid), radii and fixed sizes, in dp.
abstract final class HisaabSize {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;
  static const gutter = 20.0, sectionGap = 32.0, rowMin = 56.0, touch = 48.0, button = 56.0;
  static const rInput = 10.0, rCard = 16.0, rSheet = 32.0, rFab = 18.0;
  static const topBar = 56.0, navBar = 80.0, tabBar = 48.0, tabIndicator = 3.0;
}

const _tnum = [FontFeature.tabularFigures(), FontFeature.liningFigures()];

TextTheme _text(Color ink) {
  TextStyle u(double size, double line, FontWeight w, [double track = 0]) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    height: line / size,
    fontWeight: w,
    letterSpacing: size * track, // 0 on text: Material's default tracking looks loose in Inter
    color: ink,
    fontFeatures: _tnum,
  );
  // Every slot is 16 sp or larger (mobile standard). Quieter text uses
  // onSurfaceVariant, never a smaller size.
  return TextTheme(
    displayLarge: u(56, 62, FontWeight.w500, -0.04),
    displayMedium: u(48, 54, FontWeight.w500, -0.04),
    displaySmall: u(44, 50, FontWeight.w500, -0.04),
    headlineLarge: u(36, 42, FontWeight.w600, -0.03),
    headlineMedium: u(30, 36, FontWeight.w600, -0.03),
    headlineSmall: u(22, 28, FontWeight.w600, -0.02), // screen and section titles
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
          primary: Color(0xFF6B4A14), // bronze
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFF1E8D8),
          onPrimaryContainer: Color(0xFF6B4A14),
          secondary: Color(0xFF141416),
          onSecondary: Color(0xFFF4F4F5),
          error: Color(0xFFB3261E),
          onError: Color(0xFFFFFFFF),
          errorContainer: Color(0xFFFBE9E7),
          onErrorContainer: Color(0xFFB3261E),
          surface: Color(0xFFF4F4F5),
          onSurface: Color(0xFF141416),
          onSurfaceVariant: Color(0xFF56565B),
          surfaceContainerLowest: Color(0xFFFFFFFF),
          surfaceContainerLow: Color(0xFFFFFFFF),
          surfaceContainer: Color(0xFFFFFFFF),
          outline: Color(0xFF77777C),
          outlineVariant: Color(0xFFE3E3E6),
        )
      : const ColorScheme(
          brightness: Brightness.dark,
          primary: Color(0xFFF0D5A8), // brass
          onPrimary: Color(0xFF1C150A),
          primaryContainer: Color(0xFF2A2419),
          onPrimaryContainer: Color(0xFFF0D5A8),
          secondary: Color(0xFFF4F2EE),
          onSecondary: Color(0xFF0A0A0B),
          error: Color(0xFFFF8F80),
          onError: Color(0xFF0A0A0B),
          errorContainer: Color(0xFF3A1D1B),
          onErrorContainer: Color(0xFFFF8F80),
          surface: Color(0xFF0A0A0B),
          onSurface: Color(0xFFF4F2EE),
          onSurfaceVariant: Color(0xFFA9A8AB),
          surfaceContainerLowest: Color(0xFF161618),
          surfaceContainerLow: Color(0xFF161618),
          surfaceContainer: Color(0xFF161618),
          outline: Color(0xFF8A898C),
          outlineVariant: Color(0xFF262629),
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
