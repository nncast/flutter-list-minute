/// Data model for one "leave check" (e.g. Work, Gym) and its items.
///
/// Each item belongs to a phase: things to check before LEAVING, or things to bring
/// back when COMING BACK. Items marked must-have block the "GO" button until ticked.
enum Phase { leave, back }

class ChecklistItem {
  final String id;
  final String text;
  final bool done;
  final bool mustHave;
  final Phase phase;

  const ChecklistItem({
    required this.id,
    required this.text,
    this.done = false,
    this.mustHave = true,
    this.phase = Phase.leave,
  });

  ChecklistItem copyWith({String? text, bool? done, bool? mustHave, Phase? phase}) => ChecklistItem(
        id: id,
        text: text ?? this.text,
        done: done ?? this.done,
        mustHave: mustHave ?? this.mustHave,
        phase: phase ?? this.phase,
      );

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done, 'must': mustHave, 'phase': phase.name};

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: j['id'] as String,
        text: j['text'] as String,
        done: j['done'] as bool? ?? false,
        mustHave: j['must'] as bool? ?? true,
        phase: j['phase'] == 'back' ? Phase.back : Phase.leave,
      );
}

class Checklist {
  final String id;
  final String title; // where you are going, e.g. "Work"
  final String subject; // optional note, e.g. "Mon to Fri"
  final List<ChecklistItem> items;
  final DateTime updatedAt;
  final int safeLeaves; // times you pressed GO with every must-have ticked
  final int unsafeLeaves; // times you pressed "leave anyway"
  final DateTime? lastLeftAt;
  final List<String> lastMissing; // must-haves you left without last time (empty = safe)
  final bool awaitingReturn; // true after leaving when this check has coming-back items

  const Checklist({
    required this.id,
    required this.title,
    required this.subject,
    required this.items,
    required this.updatedAt,
    this.safeLeaves = 0,
    this.unsafeLeaves = 0,
    this.lastLeftAt,
    this.lastMissing = const [],
    this.awaitingReturn = false,
  });

  List<ChecklistItem> itemsFor(Phase p) => items.where((i) => i.phase == p).toList();
  List<ChecklistItem> mustMissing(Phase p) => itemsFor(p).where((i) => i.mustHave && !i.done).toList();
  List<ChecklistItem> optionalMissing(Phase p) => itemsFor(p).where((i) => !i.mustHave && !i.done).toList();
  int doneCountFor(Phase p) => itemsFor(p).where((i) => i.done).length;
  bool hasPhase(Phase p) => items.any((i) => i.phase == p);

  /// Safe to go = the phase has items and every must-have in it is ticked.
  bool isSafe(Phase p) => hasPhase(p) && mustMissing(p).isEmpty;
  bool isComplete(Phase p) => hasPhase(p) && doneCountFor(p) == itemsFor(p).length;
  double progressFor(Phase p) => itemsFor(p).isEmpty ? 0 : doneCountFor(p) / itemsFor(p).length;

  // Leaving-phase shortcuts used by Home.
  int get doneCount => doneCountFor(Phase.leave);
  bool get isReady => isSafe(Phase.leave);
  double get progress => progressFor(Phase.leave);

  Checklist copyWith({
    String? title,
    String? subject,
    List<ChecklistItem>? items,
    DateTime? updatedAt,
    int? safeLeaves,
    int? unsafeLeaves,
    DateTime? lastLeftAt,
    List<String>? lastMissing,
    bool? awaitingReturn,
  }) =>
      Checklist(
        id: id,
        title: title ?? this.title,
        subject: subject ?? this.subject,
        items: items ?? this.items,
        updatedAt: updatedAt ?? this.updatedAt,
        safeLeaves: safeLeaves ?? this.safeLeaves,
        unsafeLeaves: unsafeLeaves ?? this.unsafeLeaves,
        lastLeftAt: lastLeftAt ?? this.lastLeftAt,
        lastMissing: lastMissing ?? this.lastMissing,
        awaitingReturn: awaitingReturn ?? this.awaitingReturn,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'items': items.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
        'safeLeaves': safeLeaves,
        'unsafeLeaves': unsafeLeaves,
        'lastLeftAt': lastLeftAt?.toIso8601String(),
        'lastMissing': lastMissing,
        'awaitingReturn': awaitingReturn,
      };

  factory Checklist.fromJson(Map<String, dynamic> j) => Checklist(
        id: j['id'] as String,
        title: j['title'] as String,
        subject: j['subject'] as String? ?? '',
        items: (j['items'] as List<dynamic>)
            .map((e) => ChecklistItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
        safeLeaves: j['safeLeaves'] as int? ?? 0,
        unsafeLeaves: j['unsafeLeaves'] as int? ?? 0,
        lastLeftAt: j['lastLeftAt'] == null ? null : DateTime.parse(j['lastLeftAt'] as String),
        lastMissing: [...?(j['lastMissing'] as List<dynamic>?)?.cast<String>()],
        awaitingReturn: j['awaitingReturn'] as bool? ?? false,
      );
}
