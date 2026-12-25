import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Dark unless the user picks light. Kept with the other settings on the phone.
final look = ValueNotifier(ThemeMode.dark);
const _k = 'look';

Future<void> loadLook() async {
  try {
    if (await const FlutterSecureStorage().read(key: _k) == 'light') look.value = ThemeMode.light;
  } catch (_) {}
}

Future<void> toggleLook() async {
  look.value = look.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  try {
    await const FlutterSecureStorage().write(key: _k, value: look.value.name);
  } catch (_) {}
}
