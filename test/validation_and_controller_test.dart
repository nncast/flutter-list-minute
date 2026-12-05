import 'package:flutter_test/flutter_test.dart';
import 'package:list_minute/data/checklist_repository.dart';
import 'package:list_minute/data/validation.dart';
import 'package:list_minute/models/checklist.dart';
import 'package:list_minute/models/verdict.dart';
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

ChecklistItem it(String t, {bool must = true, Phase p = Phase.leave, bool done = false}) =>
    ChecklistItem(id: t, text: t, mustHave: must, phase: p, done: done);

Checklist check(List<ChecklistItem> items) =>
    Checklist(id: 'x', title: 'School', subject: '', items: items, updatedAt: DateTime(2026, 12, 1));

void main() {
  group('Validation (Tests 2 and 3)', () {
    test('missing title is rejected', () => expect(Validation.title('  '), 'Title is required.'));
    test('too-short title is rejected', () => expect(Validation.title('ab'), isNotNull));
    test('symbols-only title is rejected', () => expect(Validation.title('!!!!'), isNotNull));
    test('valid title passes', () => expect(Validation.title('School'), isNull));
    test('duplicate item in the same phase is rejected', () => expect(Validation.item('Keys', ['keys']), isNotNull));
    test('empty check cannot be saved', () => expect(Validation.itemsForSave([]), isNotNull));
    test('check with no must-have cannot be saved',
        () => expect(Validation.itemsForSave([it('Umbrella', must: false)]), isNotNull));
  });

  group('TIKO verdict', () {
    test('nothing ticked -> front, not safe', () {
      final v = verdictFor(check([it('Keys'), it('Wallet')]), Phase.leave);
      expect(v.mood, TikoMood.front);
      expect(v.safe, isFalse);
    });
    test('two must-haves missing -> wtf', () {
      final v = verdictFor(check([it('Keys'), it('Wallet'), it('Phone', done: true)]), Phase.leave);
      expect(v.mood, TikoMood.wtf);
    });
    test('one must-have missing -> raised brow', () {
      final v = verdictFor(check([it('Keys', done: true), it('Wallet')]), Phase.leave);
      expect(v.mood, TikoMood.raisedBrow);
      expect(v.headline, contains('wallet'));
    });
    test('must-haves done, extra open -> proud and safe', () {
      final v = verdictFor(check([it('Keys', done: true), it('Umbrella', must: false)]), Phase.leave);
      expect(v.mood, TikoMood.proud);
      expect(v.safe, isTrue);
    });
    test('leave-anyway line names everything missing', () => expect(rageLine([it('Keys'), it('Wallet')]), contains('keys and wallet')));
  });

  group('Controller (Tests 1, 4, 5)', () {
    test('create, tick and leave safely: counts a safe exit and resets ticks', () async {
      final repo = FakeRepo();
      final c = ChecklistController(repo);
      await c.load();
      expect(await c.addChecklist('School', '', [it('Keys'), it('Lunch box', p: Phase.back)]), isTrue);
      final id = c.lists.first.id;
      await c.toggleItem(id, c.lists.first.itemsFor(Phase.leave).first.id);
      expect(c.byId(id)!.isReady, isTrue);
      expect(await c.finishPhase(id, Phase.leave), isTrue);
      final after = c.byId(id)!;
      expect(after.safeLeaves, 1);
      expect(after.doneCount, 0);
      expect(after.awaitingReturn, isTrue);
      expect(repo.stored.first.safeLeaves, 1);
    });

    test('leave anyway records what was missing', () async {
      final repo = FakeRepo();
      final c = ChecklistController(repo);
      await c.load();
      await c.addChecklist('Gym', '', [it('Towel'), it('Shoes')]);
      final id = c.lists.first.id;
      await c.finishPhase(id, Phase.leave);
      expect(c.byId(id)!.unsafeLeaves, 1);
      expect(c.byId(id)!.lastMissing, ['Towel', 'Shoes']);
    });

    test('failed save rolls back and Retry succeeds', () async {
      final repo = FakeRepo();
      final c = ChecklistController(repo);
      await c.load();
      repo.fail = true;
      expect(await c.addChecklist('Work', '', [it('Badge')]), isFalse);
      expect(c.lists, isEmpty);
      expect(c.hasPendingSave, isTrue);
      expect(c.error, isNotNull);
      repo.fail = false;
      expect(await c.retrySave(), isTrue);
      expect(c.lists.length, 1);
    });
  });
}
