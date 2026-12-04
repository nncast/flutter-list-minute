/// Data model for one study checklist and its items.
class ChecklistItem {
  final String id;
  final String text;
  final bool done;

  const ChecklistItem({required this.id, required this.text, this.done = false});

  ChecklistItem copyWith({String? text, bool? done}) =>
      ChecklistItem(id: id, text: text ?? this.text, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done};

  factory ChecklistItem.fromJson(Map<String, dynamic> j) =>
      ChecklistItem(id: j['id'] as String, text: j['text'] as String, done: j['done'] as bool? ?? false);
}

class Checklist {
  final String id;
  final String title;
  final String subject;
  final List<ChecklistItem> items;
  final DateTime updatedAt;

  const Checklist({
    required this.id,
    required this.title,
    required this.subject,
    required this.items,
    required this.updatedAt,
  });

  int get doneCount => items.where((i) => i.done).length;
  bool get isComplete => items.isNotEmpty && doneCount == items.length;
  double get progress => items.isEmpty ? 0 : doneCount / items.length;

  Checklist copyWith({String? title, String? subject, List<ChecklistItem>? items, DateTime? updatedAt}) => Checklist(
        id: id,
        title: title ?? this.title,
        subject: subject ?? this.subject,
        items: items ?? this.items,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'items': items.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Checklist.fromJson(Map<String, dynamic> j) => Checklist(
        id: j['id'] as String,
        title: j['title'] as String,
        subject: j['subject'] as String? ?? '',
        items: (j['items'] as List<dynamic>)
            .map((e) => ChecklistItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}
