import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../db/repo.dart';
import 'theme.dart';

/// Returns true when something was saved.
Future<bool?> showAddSheet(
  BuildContext context,
  HisaabRepo repo, [
  DateTime? today,
]) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(HisaabSize.rSheet))),
  builder: (c) => SizedBox(
    height: MediaQuery.sizeOf(c).height - 72,
    child: AddSheet(repo: repo, today: today),
  ),
);

class AddSheet extends StatefulWidget {
  const AddSheet({super.key, required this.repo, this.today});
  final HisaabRepo repo;
  final DateTime? today;

  @override
  State<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<AddSheet> {
  AddKind? _kind; // null + _loan false = nothing chosen yet
  bool _loan = false;
  final _name = TextEditingController();
  final _value = TextEditingController();
  final _emi = TextEditingController();
  String? _error;
  final _valueFocus = FocusNode();

  void _fail(String m) {
    setState(() => _error = m);
    _valueFocus.requestFocus();
  }

  void _pick(AddKind? k, {bool loan = false}) => setState(() {
    _kind = k;
    _loan = loan;
    _error = null;
  });

  Future<void> _save() async {
    final Paise v;
    Paise? emiP;
    try {
      v = rupeesToPaise(_value.text);
      if (_loan && _emi.text.trim().isNotEmpty) emiP = rupeesToPaise(_emi.text);
    } on FormatException {
      _fail(_value.text.trim().isEmpty ? 'Enter the amount, like 1,50,000' : 'Enter a rupee amount, like 1,50,000');
      return;
    }
    if (v <= 0) {
      _fail('Amount must be more than zero');
      return;
    }
    final name = _name.text.trim().isEmpty
        ? (_loan ? 'Loan' : _kind!.label)
        : _name.text.trim();
    try {
    if (_loan) {
      await widget.repo.addLoan(
        name: name,
        outstanding: v,
        emiPaise: emiP,
        today: widget.today,
      );
    } else {
      await widget.repo.addAsset(
        kind: _kind!,
        name: name,
        value: v,
        today: widget.today,
      );
    }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Couldn't save that. Your entry is still here, try again.")));
      }
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    Navigator.pop(context, true);
  }

  String get _saveLabel {
    final l = _loan ? 'loan' : _kind!.label;
    final soft = l.length > 1 && l[1] == l[1].toLowerCase() && l[0] != l[0].toLowerCase();
    return 'Save ${soft ? l[0].toLowerCase() + l.substring(1) : l}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final chosen = _kind != null || _loan;
    final fig = text.displayLarge!.copyWith(fontSize: 54, height: 1.1, color: scheme.onSurface);
    Widget chip(String label, bool sel, VoidCallback f, {Key? key}) => ChoiceChip(
      key: key,
      label: Text(label),
      selected: sel,
      showCheckmark: false,
      onSelected: (_) => f(),
      selectedColor: scheme.primaryContainer,
      labelStyle: text.labelLarge?.copyWith(
        color: sel ? scheme.onPrimaryContainer : scheme.onSurface,
        fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: const VisualDensity(vertical: 1),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 4, HisaabSize.gutter, 16),
              children: [
                Text('What do you want to add?', style: text.headlineMedium),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final k in AddKind.values) chip(k.label, _kind == k && !_loan, () => _pick(k)),
                    chip('Loan', _loan, () => _pick(null, loan: true), key: const Key('addLoan')),
                  ],
                ),
                if (chosen) ...[
                  const SizedBox(height: 28),
                  Text(_loan ? 'Amount still owed' : 'Current value', style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                  TextField(
                    key: const Key('value'),
                    controller: _value,
                    focusNode: _valueFocus,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: fig,
                    cursorColor: scheme.primary,
                    decoration: InputDecoration(
                      filled: false,
                      prefixText: '₹ ',
                      prefixStyle: const TextStyle(fontFamily: 'Inter', fontSize: 40, fontWeight: FontWeight.w400),
                      border: UnderlineInputBorder(borderSide: BorderSide(color: scheme.primary, width: 2)),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: scheme.primary, width: 2)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: scheme.primary, width: 2)),
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    key: const Key('name'),
                    controller: _name,
                    style: text.bodyLarge,
                    decoration: InputDecoration(
                      filled: false,
                      labelText: 'Name',
                      hintText: _loan ? 'For example, Home loan' : 'For example, HDFC Flexi Cap',
                      border: UnderlineInputBorder(borderSide: BorderSide(color: scheme.outline)),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: scheme.outline)),
                    ),
                  ),
                  if (_loan) ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('emi'),
                      controller: _emi,
                      style: text.bodyLarge,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        filled: false,
                        labelText: 'Monthly EMI, if you know it',
                        border: UnderlineInputBorder(borderSide: BorderSide(color: scheme.outline)),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: scheme.outline)),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.shield_outlined, size: 22, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Values are typed by you and stay on this phone.', style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant))),
                ]),
              ],
            ),
          ),
          if (chosen)
            Padding(
              padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 8, HisaabSize.gutter, 16),
              child: FilledButton(key: const Key('save'), onPressed: _save, child: Text(_saveLabel)),
            ),
        ],
      ),
    );
  }
}
