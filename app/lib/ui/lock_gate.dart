import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets.dart';

/// Fingerprint/face, with the phone's PIN or pattern as fallback. Re-locks when the app leaves the foreground.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child, this.auth});
  final Widget child;
  final LocalAuthentication? auth;

  /// Lock now, from a screen inside the gate. No prompt until the user taps Unlock.
  static void lockNow(BuildContext context) =>
      context.findAncestorStateOfType<_LockGateState>()?._lock();

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  late final LocalAuthentication _auth = widget.auth ?? LocalAuthentication();
  bool _unlocked = false;
  bool _busy = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _unlock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (_busy) return; // the system prompt itself pauses the app
    if (s == AppLifecycleState.paused) _left = true;
    if (s == AppLifecycleState.resumed && _left) {
      _left = false;
      setState(() => _unlocked = false);
      _unlock();
    }
  }

  void _lock() => setState(() => _unlocked = false);

  Future<void> _unlock() async {
    if (_busy) return;
    _busy = true;
    var ok = false;
    try {
      // A phone with no screen lock at all cannot prompt; let the user in rather than lock them out.
      ok =
          !await _auth.isDeviceSupported() ||
          await _auth.authenticate(localizedReason: 'Unlock Hisaab');
    } catch (_) {
      ok = false;
    }
    _busy = false;
    if (mounted) setState(() => _unlocked = ok);
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;
    final text = panelTheme.textTheme;
    return Theme(
      data: panelTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: panelGradient),
        child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  LayoutBuilder(
                    builder: (_, b) => Guilloche(cx: b.maxWidth / 2, cy: b.maxHeight / 2 - 30, radius: 175, rings: 5, height: 480),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: HisaabSize.gutter),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hisaab',
                          style: text.displayLarge?.copyWith(
                            fontSize: 52,
                            height: 1.1,
                            fontVariations: const [FontVariation('opsz', 72), FontVariation('wght', 600)],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: Text(
                            'Locked. Use your fingerprint, face or phone PIN to open your figures.',
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(color: panelTheme.colorScheme.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 0, HisaabSize.gutter, 20),
              child: FilledButton(onPressed: _unlock, child: const Text('Unlock')),
            ),
          ],
        ),
      ),
      ),
        ),
      ),
    );
  }
}
