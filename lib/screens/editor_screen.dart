import 'package:material_ui/material_ui.dart';

import '../data/validation.dart';
import '../main.dart';
import '../models/checklist.dart';
import '../widgets/feedback.dart';
import '../widgets/test_options.dart';

/// Screen 2 – create or edit a leave check: where you go, what you must bring, what to bring back.
class EditorScreen extends StatefulWidget {
  final Checklist? existing;
  const EditorScreen({super.key, this.existing});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _quick = ['Keys', 'Wallet', 'Phone', 'ID', 'Charger', 'Umbrella', 'Earphones', 'Water bottle', 'Medicine', 'Face mask'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _subject = TextEditingController(text: widget.existing?.subject ?? '');
  final _itemCtrl = TextEditingController();
  final _itemFocus = FocusNode();
  late final List<ChecklistItem> _items = [...?widget.existing?.items];
  Phase _phase = Phase.leave;
  bool _must = true;
  String? _itemError;
  String? _listError;
  bool _submitted = false;
  String? _saveError; // stays on screen until the save succeeds

  bool get _isEdit => widget.existing != null;
  List<String> _textsIn(Phase p) => _items.where((e) => e.phase == p).map((e) => e.text).toList();

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _itemCtrl.dispose();
    _itemFocus.dispose();
    super.dispose();
  }

  void _addItem([String? quick]) {
    final text = quick ?? _itemCtrl.text;
    final err = Validation.item(text, _textsIn(_phase));
    setState(() {
      _itemError = err;
      if (err == null) {
        _items.add(ChecklistItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text.trim(),
          mustHave: _must,
          phase: _phase,
        ));
        if (quick == null) _itemCtrl.clear();
        _listError = null;
      }
    });
    if (quick == null) _itemFocus.requestFocus();
  }

  Future<void> _save() async {
    if (!_submitted) setState(() => _submitted = true);
    final formOk = _formKey.currentState!.validate();
    final listErr = Validation.itemsForSave(_items);
    setState(() => _listError = listErr);
    if (!formOk || listErr != null) {
      showError(context, 'Please fix the highlighted fields.');
      return;
    }
    final c = AppScope.of(context);
    final ok = _isEdit
        ? await c.updateChecklist(
            widget.existing!.copyWith(title: _title.text.trim(), subject: _subject.text.trim(), items: _items))
        : await c.addChecklist(_title.text, _subject.text, _items);
    if (!mounted) return;
    setState(() => _saveError = ok ? null : (c.error ?? 'Could not save.'));
    if (ok) {
      showSuccess(context, _isEdit ? 'Check updated.' : 'Check "${_title.text.trim()}" saved.');
      Navigator.pop(context);
    } else {
      // Input stays on screen – nothing is lost; user can retry.
      showError(context, c.error ?? 'Could not save.', onRetry: _save);
    }
  }

  Widget _section(String text, {Widget? trailing}) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Row(children: [
          Text(text.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )),
          const Spacer(),
          if (trailing != null) trailing,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final saving = AppScope.of(context).saving;
    final scheme = Theme.of(context).colorScheme;
    final inPhase = _items.where((e) => e.phase == _phase).toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: 'Close', icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.maybePop(context)),
        title: Text(_isEdit ? 'Edit check' : 'New check'),
        actions: const [TestOptionsButton()],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: saving ? const LinearProgressIndicator(minHeight: 3) : const SizedBox(height: 3),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            key: const Key('saveButton'),
            onPressed: saving ? null : _save,
            icon: saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4))
                : const Icon(Icons.check_rounded),
            label: Text(saving ? 'Saving…' : 'Save check'),
          ),
        ),
      ),
      body: AbsorbPointer(
        absorbing: saving,
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              const TestModeBanner(padding: EdgeInsets.only(top: 8)),
              if (_saveError != null)
                Container(
                  key: const Key('saveError'),
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                  decoration: BoxDecoration(color: const Color(0xFFC62828), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    const Icon(Icons.cloud_off_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(_saveError!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                    TextButton(
                      key: const Key('retrySave'),
                      onPressed: saving ? null : _save,
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ]),
                ),
              _section('Where are you going?'),
              TextFormField(
                key: const Key('titleField'),
                controller: _title,
                maxLength: Validation.maxTitle,
                decoration: const InputDecoration(
                  labelText: 'Check name *',
                  hintText: 'e.g. School, Work, Gym',
                  prefixIcon: Icon(Icons.door_front_door_outlined),
                ),
                validator: Validation.title,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _subject,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g. Mon to Fri, before 7:30',
                  prefixIcon: Icon(Icons.sticky_note_2_outlined),
                ),
                textInputAction: TextInputAction.next,
              ),
              _section('Items',
                  trailing: Text('${inPhase.length}/${Validation.maxItemsPerPhase}',
                      style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600))),
              SegmentedButton<Phase>(
                segments: const [
                  ButtonSegment(value: Phase.leave, label: Text('Leaving')),
                  ButtonSegment(value: Phase.back, label: Text('Coming back')),
                ],
                selected: {_phase},
                onSelectionChanged: (s) => setState(() {
                  _phase = s.first;
                  _itemError = null;
                }),
              ),
              SwitchListTile(
                key: const Key('mustSwitch'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                value: _must,
                onChanged: (v) => setState(() => _must = v),
                title: const Text('Must-have', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('TIKO will not let you GO without it'),
              ),
              TextField(
                key: const Key('itemField'),
                controller: _itemCtrl,
                focusNode: _itemFocus,
                maxLength: Validation.maxItem,
                decoration: InputDecoration(
                  labelText: _phase == Phase.leave ? 'Add something to bring' : 'Add something to bring back',
                  hintText: 'e.g. Keys',
                  errorText: _itemError,
                  prefixIcon: const Icon(Icons.add_task_rounded),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: IconButton.filled(
                      key: const Key('addItem'),
                      onPressed: _addItem,
                      icon: Icon(Icons.add_rounded, color: scheme.onPrimary),
                      tooltip: 'Add item',
                    ),
                  ),
                ),
                onSubmitted: (_) => _addItem(),
              ),
              const SizedBox(height: 4),
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final q in _quick)
                  if (!_textsIn(_phase).map((e) => e.toLowerCase()).contains(q.toLowerCase()))
                    ActionChip(label: Text('+ $q'), onPressed: () => _addItem(q)),
              ]),
              if (_listError != null)
                Container(
                  key: const Key('listError'),
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(_listError!,
                            style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w600))),
                  ]),
                ),
              const SizedBox(height: 12),
              if (inPhase.isEmpty && _listError == null)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: scheme.outlineVariant)),
                  child: Column(children: [
                    Icon(Icons.playlist_add_rounded, size: 34, color: scheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text(_phase == Phase.leave ? 'No items yet – add at least one must-have' : 'Optional: things to bring home',
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                  ]),
                ),
              for (final item in inPhase)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                      child: Row(children: [
                        Expanded(child: Text(item.text, style: Theme.of(context).textTheme.bodyLarge)),
                        FilterChip(
                          label: const Text('MUST'),
                          selected: item.mustHave,
                          showCheckmark: false,
                          selectedColor: kRed,
                          labelStyle: TextStyle(
                              color: item.mustHave ? Colors.white : kInk, fontWeight: FontWeight.w800, fontSize: 12),
                          onSelected: (v) => setState(() {
                            final i = _items.indexOf(item);
                            _items[i] = item.copyWith(mustHave: v);
                          }),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Remove item',
                          onPressed: () => setState(() => _items.remove(item)),
                        ),
                      ]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
