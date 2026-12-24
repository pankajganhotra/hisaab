import 'package:file_picker/file_picker.dart';
import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import '../portfolio/cas_pdf.dart';
import '../portfolio/cas_store.dart';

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
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Import a statement')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (_done) ..._doneView(text) else if (_preview != null) ..._previewView(text) else ..._pickView(text),
      ]),
    );
  }

  List<Widget> _pickView(TextTheme text) => [
    Text('Bring your funds in from a CAS', style: text.headlineSmall),
    const SizedBox(height: 8),
    const Text('A CAS is the consolidated statement CAMS and KFintech e-mail you. Ask for the detailed one. '
        'The file is read on this phone. Nothing is uploaded.'),
    const SizedBox(height: 20),
    OutlinedButton.icon(
      onPressed: _busy ? null : _pick,
      icon: const Icon(Icons.picture_as_pdf_outlined),
      label: Text(_name ?? 'Choose the PDF'),
    ),
    if (_path != null) ...[
      const SizedBox(height: 16),
      TextField(
        controller: _pw,
        obscureText: true,
        enableSuggestions: false,
        autocorrect: false,
        decoration: const InputDecoration(
          labelText: 'PDF password',
          helperText: 'Usually your PAN in capitals. Not saved.',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _read(),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: _busy ? null : _read, child: Text(_busy ? 'Reading' : 'Check the statement')),
    ],
    if (_error != null) ...[
      const SizedBox(height: 16),
      Semantics(liveRegion: true, child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
    ],
  ];

  List<Widget> _previewView(TextTheme text) {
    final s = _preview!;
    final total = s.holdings.fold<int>(0, (a, h) => a + h.statementValue);
    return [
      Text('Check before saving', style: text.headlineSmall),
      const SizedBox(height: 8),
      Text('Statement from ${_d(s.from)} to ${_d(s.to)}. Every balance and value added up.'),
      const SizedBox(height: 16),
      Text('${s.holdings.length} folios, ${formatInr(total)} at statement NAV', style: text.titleMedium),
      const Divider(height: 32),
      for (final h in s.holdings)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(h.name),
          subtitle: Text('Folio ${h.folio}'),
          trailing: Text(formatInr(h.statementValue)),
        ),
      const SizedBox(height: 16),
      FilledButton(onPressed: _save, child: const Text('Save to Hisaab')),
      const SizedBox(height: 8),
      const Text('Saving replaces the statement you imported before. The password is already gone.'),
    ];
  }

  List<Widget> _doneView(TextTheme text) => [
    Icon(Icons.check_circle_outline, size: 48, color: Theme.of(context).colorScheme.primary),
    const SizedBox(height: 12),
    Text('Saved on this phone', style: text.headlineSmall),
    const SizedBox(height: 8),
    const Text('The password was not kept. Open Holdings to see your funds.'),
    const SizedBox(height: 20),
    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Done')),
  ];
}

const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String _d(DateTime d) => '${d.day} ${_mon[d.month - 1]} ${d.year}';
