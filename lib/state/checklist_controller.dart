import 'package:flutter/foundation.dart';

import '../data/checklist_repository.dart';
import '../models/checklist.dart';

enum LoadStatus { idle, loading, ready, error }

/// App state: the list of checks plus loading / saving / error status.
/// Changes are applied optimistically and rolled back if saving fails, so no data is lost.
class ChecklistController extends ChangeNotifier {
  final ChecklistRepository repo;
  ChecklistController(this.repo);

  List<Checklist> _lists = [];
  LoadStatus status = LoadStatus.idle;
  bool saving = false;
  String? error;
  List<Checklist>? _pendingSave; // kept for Retry after a failed save

  List<Checklist> get lists => List.unmodifiable(_lists);
  bool get hasPendingSave => _pendingSave != null;

  Checklist? byId(String id) {
    for (final c in _lists) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      _lists = await repo.loadAll();
      status = LoadStatus.ready;
    } on StorageException catch (e) {
      error = e.message;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Persists [next]. Returns true on success. On failure the previous state is restored
  /// and [next] is kept so the user can press Retry.
  Future<bool> _commit(List<Checklist> next) async {
    final previous = _lists;
    _lists = next;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await repo.saveAll(next);
      _pendingSave = null;
      return true;
    } on StorageException catch (e) {
      _lists = previous;
      _pendingSave = next;
      error = e.message;
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<bool> retrySave() async {
    final p = _pendingSave;
    if (p == null) return true;
    return _commit(p);
  }

  Future<bool> addChecklist(String title, String subject, List<ChecklistItem> items) {
    final now = DateTime.now();
    final id = now.microsecondsSinceEpoch.toString();
    final list = Checklist(
      id: id,
      title: title.trim(),
      subject: subject.trim(),
      updatedAt: now,
      items: [
        for (var i = 0; i < items.length; i++)
          ChecklistItem(id: '$id-$i', text: items[i].text.trim(), mustHave: items[i].mustHave, phase: items[i].phase),
      ],
    );
    return _commit([list, ..._lists]);
  }

  Future<bool> updateChecklist(Checklist updated) =>
      _commit([for (final c in _lists) c.id == updated.id ? updated.copyWith(updatedAt: DateTime.now()) : c]);

  Future<bool> toggleItem(String listId, String itemId) {
    final c = byId(listId);
    if (c == null) return Future.value(false);
    final items = [for (final i in c.items) i.id == itemId ? i.copyWith(done: !i.done) : i];
    return updateChecklist(c.copyWith(items: items));
  }

  /// Leaving (or coming back). Records whether it was safe, which must-haves were missing,
  /// and un-ticks that phase so the check is ready for next time.
  Future<bool> finishPhase(String listId, Phase phase, {DateTime? now}) {
    final c = byId(listId);
    if (c == null) return Future.value(false);
    final t = now ?? DateTime.now();
    final missing = c.mustMissing(phase).map((e) => e.text).toList();
    final reset = [for (final i in c.items) i.phase == phase ? i.copyWith(done: false) : i];
    if (phase == Phase.back) {
      return updateChecklist(c.copyWith(items: reset, awaitingReturn: false));
    }
    return updateChecklist(c.copyWith(
      items: reset,
      safeLeaves: missing.isEmpty ? c.safeLeaves + 1 : c.safeLeaves,
      unsafeLeaves: missing.isEmpty ? c.unsafeLeaves : c.unsafeLeaves + 1,
      lastLeftAt: t,
      lastMissing: missing,
      awaitingReturn: c.hasPhase(Phase.back),
    ));
  }

  Future<bool> deleteChecklist(String id) => _commit(_lists.where((c) => c.id != id).toList());
}
