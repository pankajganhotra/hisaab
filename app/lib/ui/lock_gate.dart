import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Fingerprint/face, with the phone's PIN or pattern as fallback. Re-locks when the app leaves the foreground.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child, this.auth});
  final Widget child;
  final LocalAuthentication? auth;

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
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 16),
            const Text('Hisaab is locked'),
            const SizedBox(height: 16),
            FilledButton(onPressed: _unlock, child: const Text('Unlock')),
          ],
        ),
      ),
    );
  }
}
