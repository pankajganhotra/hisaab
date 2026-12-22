import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../db/repo.dart';

/// Returns true when something was saved.
Future<bool?> showAddSheet(
  BuildContext context,
  HisaabRepo repo, [
  DateTime? today,
]) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => AddSheet(repo: repo, today: today),
);

class AddSheet extends StatefulWidget {
  const AddSheet({super.key, required this.repo, this.today});
  final HisaabRepo repo;
  final DateTime? today;

  @override
  State<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<AddSheet> {
  AddKind? _kind; // null + _loan false = picker
  bool _loan = false;
  final _name = TextEditingController();
  final _value = TextEditingController();
  final _emi = TextEditingController();
  String? _error;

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
      setState(() => _error = 'Enter a rupee amount, like 1,50,000');
      return;
    }
    if (v <= 0) {
      setState(() => _error = 'Amount must be more than zero');
      return;
    }
    final name = _name.text.trim().isEmpty
        ? (_loan ? 'Loan' : _kind!.label)
        : _name.text.trim();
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
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final picking = _kind == null && !_loan;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + inset),
      child: SingleChildScrollView(
        child: picking
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What do you want to add?', style: text.titleLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in AddKind.values)
                        ActionChip(
                          label: Text(k.label),
                          onPressed: () => _pick(k),
                        ),
                      ActionChip(
                        key: const Key('addLoan'),
                        avatar: const Icon(
                          Icons.remove_circle_outline,
                          size: 18,
                        ),
                        label: const Text('Loan'),
                        onPressed: () => _pick(null, loan: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Values are typed by you and stay on this phone.',
                    style: text.bodyMedium,
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => _pick(null),
                      ),
                      Text(
                        _loan ? 'Add a loan' : 'Add ${_kind!.label}',
                        style: text.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('name'),
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: _loan
                          ? 'Loan name (e.g. Home loan)'
                          : 'Name (e.g. HDFC Flexi Cap)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('value'),
                    controller: _value,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _loan
                          ? 'Amount still owed (₹)'
                          : 'Current value (₹)',
                      border: const OutlineInputBorder(),
                      errorText: _error,
                    ),
                  ),
                  if (_loan) ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('emi'),
                      controller: _emi,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Monthly EMI (₹, optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('save'),
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
