import 'package:flutter_test/flutter_test.dart';
import 'package:list_minute/data/checklist_repository.dart';
import 'package:list_minute/data/validation.dart';
import 'package:list_minute/models/checklist.dart';
import 'package:list_minute/state/checklist_controller.dart';

/// In-memory repository used only by tests; can be switched to fail.
class FakeRepo implements ChecklistRepository {
  List<Checklist> stored = [];
  bool fail = false;
  @override
  Future<List<Checklist>> loadAll() async {
    if (fail) throw StorageException('load failed');
    return stored;
  }

  @override
  Future<void> saveAll(List<Checklist> lists) async {
    if (fail) throw StorageException('save failed');
    stored = lists;
  }
}

void main() {
  group('Validation (Tests 2 and 3)', () {
    test('missing title is rejected', () => expect(Validation.title('  '), 'Title is required.'));
    test('too-short title is rejected', () => expect(Validation.title('ab'), isNotNull));
    test('symbols-only title is rejected', () => expect(Validation.title('!!!!'), isNotNull));
    test('valid title passes', () => expect(Validation.title('Math review'), isNull));
    test('duplicate item is rejected', () => expect(Validation.item('Read ch.1', ['read ch.1']), isNotNull));
    test('empty list cannot be saved', () => expect(Validation.itemsForSave([]), isNotNull));
  });

  group('Controller (Tests 1, 4, 5)', () {
    test('successful create + toggle updates state and storage', () async {
      final repo = FakeRepo();
      final c = ChecklistController(repo);
      await c.load();
      expect(await c.addChecklist('Math review', 'Math', ['Ch 1', 'Ch 2']), isTrue);
      final id = c.lists.first.id;
      await c.toggleItem(id, c.lists.first.items.first.id);
      expect(c.byId(id)!.doneCount, 1);
      expect(repo.stored.first.doneCount, 1);
    });

    test('failed save rolls back and Retry succeeds', () async {
      final repo = FakeRepo();
      final c = ChecklistController(repo);
      await c.load();
      repo.fail = true;
      expect(await c.addChecklist('Science', '', ['Lab notes']), isFalse);
      expect(c.lists, isEmpty);
      expect(c.hasPendingSave, isTrue);
      expect(c.error, isNotNull);
      repo.fail = false;
      expect(await c.retrySave(), isTrue);
      expect(c.lists.length, 1);
    });
  });
}
