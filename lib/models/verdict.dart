import 'checklist.dart';

/// TIKO's faces (drawn in Aseprite, design/tiko/). Each one is assets/tiko/<file>.png.
/// Normal faces = you are safe. Meme faces (raised brow, wtf, disappointed) = something is still missing.
enum TikoMood {
  front('front'),
  happy('happy'),
  chad('chad'),
  smug('smug'),
  proud('proud'),
  raisedBrow('raised_brow'),
  wtf('wtf'),
  disappointed('disappointed');

  const TikoMood(this.file);
  final String file;
}

/// What TIKO shows for a check in one phase: a face, a big line and a small line.
class Verdict {
  final TikoMood mood;
  final String headline;
  final String detail;
  final bool safe;
  const Verdict(this.mood, this.headline, this.detail, this.safe);
}

/// Pure rule, kept separate so it can be unit-tested:
/// - nothing ticked yet            -> front        ("go on. check. i'm watching.")
/// - 2+ must-haves still missing   -> wtf          ("WHERE IS YOUR KEYS??")
/// - exactly 1 must-have missing   -> raised brow  ("bro forgot the wallet.")
/// - must-haves done, extras open  -> proud        (safe)
/// - everything ticked             -> happy        ("safe. go.")
/// The disappointed face is used when you try to leave anyway (see the leave dialog).
Verdict verdictFor(Checklist c, Phase p) {
  final items = c.itemsFor(p);
  final missing = c.mustMissing(p);
  final extras = c.optionalMissing(p);
  final leaving = p == Phase.leave;
  if (items.isEmpty) {
    return Verdict(TikoMood.front, 'nothing here.', leaving ? 'Add items to this check.' : 'No coming-back items.', false);
  }
  if (c.doneCountFor(p) == 0 && missing.isNotEmpty) {
    return Verdict(TikoMood.front, 'go on. check.',
        leaving ? 'i\'m watching. ${missing.length} must-haves to go.' : 'what are you bringing back?', false);
  }
  if (missing.length >= 2) {
    return Verdict(TikoMood.wtf, 'WHERE IS YOUR ${missing.first.text.toUpperCase()}??',
        '${missing.length} must-haves still missing.', false);
  }
  if (missing.length == 1) {
    return Verdict(TikoMood.raisedBrow, 'bro forgot the ${missing.first.text.toLowerCase()}.',
        'one must-have left. you are not safe yet.', false);
  }
  if (extras.isNotEmpty) {
    return Verdict(TikoMood.proud, leaving ? 'safe. you can go.' : 'safe. welcome back.',
        'the ${extras.first.text.toLowerCase()} is your problem now.', true);
  }
  return Verdict(TikoMood.happy, leaving ? 'safe. go.' : 'all back. nice.', 'everything ticked.', true);
}

/// The passive-aggressive line TIKO says when you press GO with must-haves missing.
String rageLine(List<ChecklistItem> missing) {
  final names = missing.map((e) => e.text.toLowerCase()).toList();
  final list = names.length == 1 ? names.first : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  return 'oh no, go ahead. who needs $list anyway? i\'ll just be here. being right.';
}
