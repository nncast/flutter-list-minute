import 'package:flutter/material.dart';

import '../main.dart';
import '../models/checklist.dart';
import '../models/verdict.dart';

export '../models/verdict.dart' show TikoMood;

/// TIKO, the List Minute mascot. Each mood is one hand-drawn pixel picture in assets/tiko/.
/// Meme faces (side-eye, panic, rage, eyebrow, skull) appear while something is missing:
/// TIKO doing rage-comic and eyebrow-raise memes in a sketchy style.
/// The normal faces come back as soon as you are safe.
class Tiko extends StatelessWidget {
  final TikoMood mood;
  final double height;
  const Tiko(this.mood, {super.key, this.height = 120});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, a) => ScaleTransition(
          scale: Tween(begin: 0.85, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          child: FadeTransition(opacity: a, child: child),
        ),
        child: Image.asset(
          'assets/tiko/${mood.name}.png',
          key: ValueKey(mood),
          height: height,
          filterQuality: FilterQuality.none, // keep the pixel-doodle look
          semanticLabel: 'TIKO looks ${mood.name}',
        ),
      );
}

/// Shown after GO with every must-have ticked: chad TIKO says "nice.".
Future<void> showGoScreen(BuildContext context, Checklist list, Phase phase) => showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Safe to go',
      pageBuilder: (d, _, __) => _GoScreen(list: list, phase: phase),
    );

class _GoScreen extends StatelessWidget {
  final Checklist list;
  final Phase phase;
  const _GoScreen({required this.list, required this.phase});

  @override
  Widget build(BuildContext context) {
    final leaving = phase == Phase.leave;
    return Material(
      color: kYellow,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 12),
            Text(leaving ? 'SAFE TO LEAVE' : 'ALL BACK HOME',
                style: const TextStyle(letterSpacing: 3, fontWeight: FontWeight.w700, color: kInk)),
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
                  const Text('items checked'),
                  const Spacer(),
                  Text('${list.doneCountFor(phase)} / ${list.itemsFor(phase).length}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
                if (leaving)
                  Row(children: [
                    const Text('safe exits'),
                    const Spacer(),
                    Text('${list.safeLeaves + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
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
                child: Text(leaving ? 'Go' : 'Thanks, TIKO'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Shown when you press GO while must-haves are missing. Returns true for "leave anyway".
Future<bool> showRageDialog(BuildContext context, List<ChecklistItem> missing) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (d) => Dialog(
      backgroundColor: kPaper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: kInk, width: 2.5)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Tiko(TikoMood.rage, height: 150),
          const SizedBox(height: 8),
          Text(rageLine(missing),
              key: const Key('rageText'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: kInk, height: 1.25)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('fineCheck'),
              onPressed: () => Navigator.pop(d, false),
              child: const Text("Fine, I'll check"),
            ),
          ),
          TextButton(
            key: const Key('leaveAnyway'),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('leave anyway\n(TIKO is not responsible)', textAlign: TextAlign.center, style: TextStyle(color: kRed)),
          ),
        ]),
      ),
    ),
  );
  return r == true;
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
