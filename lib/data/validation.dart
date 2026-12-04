/// Input validation rules for the checklist editor (kept separate so they can be unit-tested).
class Validation {
  static const int maxTitle = 40;
  static const int maxItem = 80;
  static const int maxItems = 20;

  /// Returns an error message, or null when the title is valid.
  static String? title(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Title is required.';
    if (v.length < 3) return 'Title must be at least 3 characters.';
    if (v.length > maxTitle) return 'Title must be $maxTitle characters or fewer.';
    if (!RegExp(r"[A-Za-z0-9]").hasMatch(v)) return 'Title must contain letters or numbers.';
    return null;
  }

  /// Validates a new checklist item against the items already in the list.
  static String? item(String? value, List<String> existing) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Item text is required.';
    if (v.length > maxItem) return 'Item must be $maxItem characters or fewer.';
    if (existing.map((e) => e.toLowerCase()).contains(v.toLowerCase())) return 'This item is already in the list.';
    if (existing.length >= maxItems) return 'A checklist can have at most $maxItems items.';
    return null;
  }

  /// A checklist needs at least one item before it can be saved.
  static String? itemsForSave(List<String> items) => items.isEmpty ? 'Add at least one item before saving.' : null;
}
