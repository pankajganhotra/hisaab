import 'package:file_picker/file_picker.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import '../portfolio/cas_pdf.dart';
import '../portfolio/cas_store.dart';
import 'holdings_screen.dart' show fmtDate;
import 'theme.dart';
import 'widgets.dart';

/// Pick the CAS PDF, give its password, check it, then save. Nothing leaves the phone.
class CasImportScreen extends StatefulWidget {
  const CasImportScreen({super.key, required this.store});
  final CasStore store;

  @override
  State<CasImportScreen> createState() => _CasImportScreenState();
}

class _CasImportScreenState extends State<CasImportScreen> {
  String? _path, _name, _error;
  final _pw = TextEditingController();
  CasStatement? _preview;
  bool _busy = false, _done = false;

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final r = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (r.isEmpty || r.first.path == null) return;
    final f = r.first;
    setState(() {
      _path = f.path;
      _name = f.name;
      _error = null;
    });
  }

  Future<void> _read() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final text = await casPdfText(_path!, _pw.text);
      final res = parseCas(text);
      if (!res.ok) {
        _error = 'This statement imported nothing, so no partial numbers were saved. ${res.error}. '
            'Use the detailed CAS from CAMS or KFintech, not a reprinted or MF Central copy.';
      } else {
        _preview = res.statement;
      }
    } on WrongPassword {
      _error = 'That password did not open the file. Nothing was saved.';
    } catch (_) {
      _error = 'We could not read this file as a statement. Nothing was saved.';
    }
    _pw.clear();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _save() async {
    await widget.store.replace(_preview!);
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_done || _preview != null ? '' : 'Import a statement')),
    body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
      if (_done) ..._doneView(context) else if (_preview != null) ..._previewView(context) else ..._pickView(context),
    ]),
  );

  static const _pad = EdgeInsets.symmetric(horizontal: 24);

  List<Widget> _pickView(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme, slate = t.colorScheme.onSurfaceVariant;
    Widget step(int n, String title, Widget body) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primaryContainer),
        child: Text('$n', textScaler: TextScaler.noScaling, style: text.titleSmall?.copyWith(color: t.colorScheme.primary)),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 5),
        Text(title, style: text.titleMedium),
        const SizedBox(height: 4),
        body,
      ])),
    ]);
    return [
      Padding(
        padding: _pad,
        child: Text('Every mutual fund you hold, from one PDF. It is read on this phone and never uploaded.', style: text.bodyLarge?.copyWith(color: slate)),
      ),
      const SizedBox(height: 24),
      Panel(
        child: Column(children: [
          step(1, 'Ask for your statement', Text('Request the detailed Consolidated Account Statement (CAS) from CAMS or KFintech. It arrives by e-mail.', style: text.bodyMedium?.copyWith(color: slate))),
          const SizedBox(height: 26),
          step(2, 'Choose the PDF', Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: t.colorScheme.primaryContainer, foregroundColor: t.colorScheme.onPrimaryContainer),
              onPressed: _busy ? null : _pick,
              icon: Icon(_path == null ? Icons.picture_as_pdf_outlined : Icons.check_rounded),
              label: Text(_name ?? 'Choose the PDF', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          )),
          if (_path != null) ...[
            const SizedBox(height: 26),
            step(3, 'Enter its password', Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                controller: _pw,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'PDF password', helperText: 'The one you set when you asked for it. Not saved.'),
                onSubmitted: (_) => _read(),
              ),
            )),
          ],
        ]),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Semantics(liveRegion: true, child: Text(_error!, style: text.bodyLarge?.copyWith(color: t.colorScheme.error))),
        ),
      if (_path != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: FilledButton(onPressed: _busy ? null : _read, child: Text(_busy ? 'Reading' : 'Check the statement')),
        ),
    ];
  }

  List<Widget> _previewView(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme, slate = t.colorScheme.onSurfaceVariant;
    final s = _preview!;
    final total = s.holdings.fold<int>(0, (a, h) => a + h.statementValue);
    return [
      Padding(
        padding: _pad,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Check before saving', style: text.headlineMedium),
          const SizedBox(height: 20),
          Money(whole(total), size: 48),
          const SizedBox(height: 6),
          Text('${s.holdings.length} folios, ${fmtDate(s.from)} to ${fmtDate(s.to)}. Every balance and value added up.', style: text.bodyLarge?.copyWith(color: slate)),
        ]),
      ),
      const SizedBox(height: 24),
      Panel(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: [
          for (final h in s.holdings) MoneyRow(name: h.name, sub: 'Folio ${h.folio}', value: whole(h.statementValue)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FilledButton(onPressed: _save, child: const Text('Save to $appName')),
          const SizedBox(height: 14),
          Text(
            'This replaces an earlier statement. In your total, these funds are counted instead of any mutual fund amounts you typed.',
            style: text.bodyMedium?.copyWith(color: slate),
          ),
        ]),
      ),
    ];
  }

  List<Widget> _doneView(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
        child: Column(children: [
          ArcGauge(parts: const [1], child: Icon(Icons.check_rounded, size: 56, color: t.colorScheme.primary)),
          const SizedBox(height: 32),
          Text('Saved on this phone', textAlign: TextAlign.center, style: text.headlineMedium),
          const SizedBox(height: 10),
          Text('The password was not kept.', textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 32),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('See your funds')),
        ]),
      ),
    ];
  }
}
