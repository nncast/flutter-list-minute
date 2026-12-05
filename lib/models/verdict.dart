import 'checklist.dart';

/// TIKO's faces. Normal faces = you are safe. Meme faces = something is still missing.
enum TikoMood { front, happy, chad, sad, sleepy, smug, lockin, sideeye, panic, rage, eyebrow, skull }

/// What TIKO shows for a check in one phase: a face, a big line and a small line.
class Verdict {
  final TikoMood mood;
  final String headline;
  final String detail;
  final bool safe;
  const Verdict(this.mood, this.headline, this.detail, this.safe);
}

/// Pure rule, kept separate so it can be unit-tested:
/// - nothing ticked yet            -> eyebrow  ("go on. check. i'm watching.")
/// - 2+ must-haves still missing   -> panic    ("WHERE IS YOUR KEYS??")
/// - exactly 1 must-have missing   -> side-eye ("bro forgot the wallet.")
/// - must-haves done, extras open  -> front    (safe, normal face again)
/// - everything ticked             -> happy    ("safe. go.")
/// The rage face is used only when you try to leave anyway (see the leave dialog).
Verdict verdictFor(Checklist c, Phase p) {
  final items = c.itemsFor(p);
  final missing = c.mustMissing(p);
  final extras = c.optionalMissing(p);
  final leaving = p == Phase.leave;
  if (items.isEmpty) {
    return Verdict(TikoMood.sleepy, 'nothing here.', leaving ? 'Add items to this check.' : 'No coming-back items.', false);
  }
  if (c.doneCountFor(p) == 0 && missing.isNotEmpty) {
    return Verdict(TikoMood.eyebrow, 'go on. check.',
        leaving ? 'i\'m watching. ${missing.length} must-haves to go.' : 'what are you bringing back?', false);
  }
  if (missing.length >= 2) {
    return Verdict(TikoMood.panic, 'WHERE IS YOUR ${missing.first.text.toUpperCase()}??',
        '${missing.length} must-haves still missing.', false);
  }
  if (missing.length == 1) {
    return Verdict(TikoMood.sideeye, 'bro forgot the ${missing.first.text.toLowerCase()}.',
        'one must-have left. you are not safe yet.', false);
  }
  if (extras.isNotEmpty) {
    return Verdict(TikoMood.front, leaving ? 'safe. you can go.' : 'safe. welcome back.',
        'the ${extras.first.text.toLowerCase()} is your problem now.', true);
  }
  return Verdict(TikoMood.happy, leaving ? 'safe. go.' : 'all back. nice.', 'everything ticked.', true);
}

/// The line TIKO says when you press "leave anyway" with must-haves missing.
String rageLine(List<ChecklistItem> missing) =>
    'listen here you little sh*t. you still don\'t have: ${missing.map((e) => e.text.toLowerCase()).join(', ')}.';
