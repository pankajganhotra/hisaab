import 'package:material_ui/material_ui.dart';

/// Clean Material 3 until the TVC-150 design tokens land. Body text is 16 px minimum.
ThemeData hisaabTheme(Brightness b) {
  final base = ThemeData(
    colorSchemeSeed: const Color(0xFF0E6B5C),
    brightness: b,
    useMaterial3: true,
  );
  final t = base.textTheme;
  return base.copyWith(
    textTheme: t.copyWith(
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 16, height: 1.5),
      bodySmall: t.bodySmall?.copyWith(fontSize: 16, height: 1.5),
      labelLarge: t.labelLarge?.copyWith(fontSize: 16),
    ),
  );
}
