import 'package:flutter/material.dart';

import '../data/validation.dart';
import '../main.dart';
import '../models/checklist.dart';
import '../widgets/feedback.dart';
import '../widgets/test_options.dart';

/// Screen 2 – create a new checklist or edit an existing one (title, subject, items).
class EditorScreen extends StatefulWidget {
  final Checklist? existing;
  const EditorScreen({super.key, this.existing});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _subject = TextEditingController(text: widget.existing?.subject ?? '');
  final _itemCtrl = TextEditingController();
  final _itemFocus = FocusNode();
  late final List<ChecklistItem> _items = [...?widget.existing?.items];
  String? _itemError;
  String? _listError;
  bool _submitted = false;
  String? _saveError; // stays on screen until the save succeeds

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _itemCtrl.dispose();
    _itemFocus.dispose();
    super.dispose();
  }

  void _addItem() {
    final err = Validation.item(_itemCtrl.text, _items.map((e) => e.text).toList());
    setState(() {
      _itemError = err;
      if (err == null) {
        _items.add(ChecklistItem(id: DateTime.now().microsecondsSinceEpoch.toString(), text: _itemCtrl.text.trim()));
        _itemCtrl.clear();
        _listError = null;
      }
    });
    _itemFocus.requestFocus();
  }

  Future<void> _save() async {
    if (!_submitted) setState(() => _submitted = true);
    final formOk = _formKey.currentState!.validate();
    final listErr = Validation.itemsForSave(_items.map((e) => e.text).toList());
    setState(() => _listError = listErr);
    if (!formOk || listErr != null) {
      showError(context, 'Please fix the highlighted fields.');
      return;
    }
    final c = AppScope.of(context);
    final ok = _isEdit
        ? await c.updateChecklist(
            widget.existing!.copyWith(title: _title.text.trim(), subject: _subject.text.trim(), items: _items))
        : await c.addChecklist(_title.text, _subject.text, _items.map((e) => e.text).toList());
    if (!mounted) return;
    setState(() => _saveError = ok ? null : (c.error ?? 'Could not save.'));
    if (ok) {
      showSuccess(context, _isEdit ? 'Checklist updated.' : 'Checklist "${_title.text.trim()}" saved.');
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
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(_isEdit ? 'Edit checklist' : 'New checklist'),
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
            label: Text(saving ? 'Saving…' : 'Save checklist'),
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
                      child: Text(_saveError!,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                    TextButton(
                      key: const Key('retrySave'),
                      onPressed: saving ? null : _save,
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ]),
                ),
              _section('Details'),
              TextFormField(
                key: const Key('titleField'),
                controller: _title,
                maxLength: Validation.maxTitle,
                decoration: const InputDecoration(
                  labelText: 'Checklist title *',
                  hintText: 'e.g. Math Review',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: Validation.title,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _subject,
                decoration: const InputDecoration(
                  labelText: 'Subject (optional)',
                  hintText: 'e.g. Mathematics',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                textInputAction: TextInputAction.next,
              ),
              _section(
                'Items',
                trailing: Text('${_items.length}/${Validation.maxItems}',
                    style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
              ),
              TextField(
                key: const Key('itemField'),
                controller: _itemCtrl,
                focusNode: _itemFocus,
                decoration: InputDecoration(
                  labelText: 'Add an item',
                  hintText: 'e.g. Chapter 1 exercises',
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
              if (_listError != null)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_listError!,
                          style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ),
              const SizedBox(height: 12),
              if (_items.isEmpty && _listError == null)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(children: [
                    Icon(Icons.playlist_add_rounded, size: 34, color: scheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('No items yet – add at least one', style: TextStyle(color: scheme.onSurfaceVariant)),
                  ]),
                ),
              for (var i = 0; i < _items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                      child: Row(children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                          child: Text('${i + 1}',
                              style: TextStyle(
                                  color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_items[i].text, style: Theme.of(context).textTheme.bodyLarge)),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Remove item',
                          onPressed: () => setState(() => _items.removeAt(i)),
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
