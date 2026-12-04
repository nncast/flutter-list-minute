import 'package:flutter/material.dart';

import '../main.dart';
import '../models/checklist.dart';
import '../screens/detail_screen.dart';

/// TIKO, the List Minute mascot. Each mood is one hand-drawn picture in assets/tiko/.
enum TikoMood { smug, chad, lockin, happy, sad, sleepy, front }

class Tiko extends StatelessWidget {
  final TikoMood mood;
  final double height;
  const Tiko(this.mood, {super.key, this.height = 120});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/tiko/${mood.name}.png',
        height: height,
        filterQuality: FilterQuality.none, // keep the pixel-doodle look
        semanticLabel: 'TIKO the mascot',
      );
}

/// A list is "getting old" when it is not finished and was not touched for a day.
bool isOld(Checklist l) => !l.isComplete && DateTime.now().difference(l.updatedAt).inHours >= 24;

/// Opens a checklist from anywhere (used by the lock-in note and sheet).
void openList(BuildContext context, Checklist l, {bool replace = false}) {
  final route = MaterialPageRoute(builder: (_) => DetailScreen(listId: l.id));
  replace ? Navigator.pushReplacement(context, route) : Navigator.push(context, route);
}

/// Shown when the last item of a list is ticked: chad TIKO says "nice.".
/// If other lists are still not finished, TIKO then says "lock in.".
Future<void> celebrateDone(BuildContext context, Checklist done) async {
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'List complete',
    pageBuilder: (d, _, __) => _DoneScreen(list: done),
  );
  if (!context.mounted) return;
  final waiting = AppScope.of(context).lists.where((l) => l.id != done.id && !l.isComplete).toList()
    ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
  if (waiting.isNotEmpty) await showLockIn(context, waiting);
}

class _DoneScreen extends StatelessWidget {
  final Checklist list;
  const _DoneScreen({required this.list});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kYellow,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 12),
            const Text('LIST COMPLETE', style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w700, color: kInk)),
            const Text('nice.', style: TextStyle(fontSize: 76, fontWeight: FontWeight.w900, color: kInk, height: 1.1)),
            const Expanded(child: Center(child: Tiko(TikoMood.chad, height: 260))),
            InkBox(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('RECEIPT', style: TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.w700, fontSize: 12)),
                const SizedBox(height: 4),
                Text(list.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const Divider(color: kInk, thickness: 1.5, height: 18),
                Row(children: [
                  const Text('items done'),
                  const Spacer(),
                  Text('${list.doneCount} / ${list.items.length}', style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
                const Row(children: [Text('TIKO approval'), Spacer(), Text('yes.', style: TextStyle(fontWeight: FontWeight.w800))]),
              ]),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('thanksTiko'),
                onPressed: () => Navigator.pop(context),
                child: const Text('Thanks, TIKO'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Bottom sheet: "lock in." with the lists that are still waiting (oldest first).
Future<void> showLockIn(BuildContext context, List<Checklist> waiting) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: kPaper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: kInk, width: 2.5),
      ),
      builder: (s) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Tiko(TikoMood.lockin, height: 150),
            const Text('lock in.', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: kInk)),
            const SizedBox(height: 4),
            const Text('You finished one. Cute.\nThese are still waiting:', textAlign: TextAlign.center),
            const SizedBox(height: 14),
            for (final l in waiting.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkBox(
                  onTap: () {
                    Navigator.pop(s);
                    openList(context, l, replace: true);
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(children: [
                    Expanded(
                      child: Text(l.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    Text('${l.doneCount}/${l.items.length}', style: const TextStyle(fontWeight: FontWeight.w700, color: kRed)),
                  ]),
                ),
              ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('lockIn'),
                onPressed: () {
                  Navigator.pop(s);
                  openList(context, waiting.first, replace: true);
                },
                child: const Text('Lock in'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(s),
              child: const Text('later (TIKO will remember)', style: TextStyle(color: Colors.black54)),
            ),
          ]),
        ),
      ),
    );

/// Yellow sticky note on Home when some lists are getting old.
class LockInNote extends StatelessWidget {
  final List<Checklist> old;
  const LockInNote({super.key, required this.old});

  @override
  Widget build(BuildContext context) {
    final n = old.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Transform.rotate(
        angle: -0.02,
        child: InkBox(
          color: kYellow,
          onTap: () => openList(context, old.first),
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('lock in.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text('$n ${n == 1 ? 'list is' : 'lists are'} getting old.\nTIKO is not mad. Yet.'),
                const SizedBox(height: 6),
                const Text('open oldest →',
                    style: TextStyle(fontWeight: FontWeight.w800, decoration: TextDecoration.underline)),
              ]),
            ),
            const Tiko(TikoMood.lockin, height: 96),
          ]),
        ),
      ),
    );
  }
}

/// The List Minute "notebook" box: white, black outline and a solid offset shadow.
class InkBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final VoidCallback? onTap;
  const InkBox({super.key, required this.child, this.padding = EdgeInsets.zero, this.color = Colors.white, this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(16);
    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: kInk, offset: Offset(4, 4))],
      ),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: r, side: const BorderSide(color: kInk, width: 2.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}
