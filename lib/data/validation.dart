import '../models/checklist.dart';

/// Input validation rules for the check editor (kept separate so they can be unit-tested).
class Validation {
  static const int maxTitle = 40;
  static const int maxItem = 40;
  static const int maxItemsPerPhase = 20;

  /// Returns an error message, or null when the title is valid.
  static String? title(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Title is required.';
    if (v.length < 3) return 'Title must be at least 3 characters.';
    if (v.length > maxTitle) return 'Title must be $maxTitle characters or fewer.';
    if (!RegExp(r"[A-Za-z0-9]").hasMatch(v)) return 'Title must contain letters or numbers.';
    return null;
  }

  /// Validates a new item against the items already in the same phase.
  static String? item(String? value, List<String> existingInPhase) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Item text is required.';
    if (v.length > maxItem) return 'Item must be $maxItem characters or fewer.';
    if (existingInPhase.map((e) => e.toLowerCase()).contains(v.toLowerCase())) return 'This item is already in the list.';
    if (existingInPhase.length >= maxItemsPerPhase) return 'A list can have at most $maxItemsPerPhase items.';
    return null;
  }

  /// A check needs at least one leaving item, and at least one of them must be a must-have.
  static String? itemsForSave(List<ChecklistItem> items) {
    final leaving = items.where((i) => i.phase == Phase.leave).toList();
    if (leaving.isEmpty) return 'Add at least one item before saving.';
    if (!leaving.any((i) => i.mustHave)) return 'Mark at least one leaving item as a must-have.';
    return null;
  }
}
