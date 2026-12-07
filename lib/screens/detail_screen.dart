import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/checklist.dart';
import '../models/verdict.dart';
import '../widgets/feedback.dart';
import '../widgets/test_options.dart';
import '../widgets/tiko.dart';
import 'editor_screen.dart';

/// Screen 3 – the door check. Tick items, TIKO reacts, then GO (or get yelled at).
class DetailScreen extends StatefulWidget {
  final String listId;
  final Phase phase;
  const DetailScreen({super.key, required this.listId, this.phase = Phase.leave});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Phase _phase = widget.phase;

  Future<void> _delete(Checklist list) async {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error, size: 32),
        title: const Text('Delete check?'),
        content: Text('"${list.title}" will be removed.', textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: scheme.error, foregroundColor: scheme.onError, minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await c.deleteChecklist(list.id);
    if (!mounted) return;
    if (ok) {
      showSuccess(context, 'Check deleted.');
      Navigator.pop(context);
    } else {
      showError(context, c.error ?? 'Could not delete.', onRetry: c.retrySave);
    }
  }

  Future<void> _go(Checklist list) async {
    final c = AppScope.of(context);
    final missing = list.mustMissing(_phase);
    if (missing.isNotEmpty) {
      final anyway = await showRageDialog(context, missing);
      if (!anyway || !mounted) return;
    }
    final safe = missing.isEmpty;
    final ok = await c.finishPhase(list.id, _phase);
    if (!mounted) return;
    if (!ok) {
      showError(context, c.error ?? 'Could not save.', onRetry: c.retrySave);
      return;
    }
    if (safe) {
      await showGoScreen(context, list, _phase);
    } else {
      showInfo(context, 'ok. you left without ${missing.length} must-have${missing.length == 1 ? '' : 's'}. TIKO saw that.');
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final list = c.byId(widget.listId);
    if (list == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('This check no longer exists.')));
    }
    final v = verdictFor(list, _phase);
    final items = list.itemsFor(_phase);
    final missing = list.mustMissing(_phase);
    final leaving = _phase == Phase.leave;
    return Scaffold(
      appBar: AppBar(
        title: Text(list.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditorScreen(existing: list))),
          ),
          IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(list)),
          const TestOptionsButton(),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: c.saving ? const LinearProgressIndicator(minHeight: 3) : const SizedBox(height: 3),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          key: const Key('goButton'),
          style: FilledButton.styleFrom(
            backgroundColor: v.safe ? kInk : kRed,
            minimumSize: const Size(64, 60),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          onPressed: c.saving || items.isEmpty ? null : () => _go(list),
          child: Text(v.safe
              ? (leaving ? 'GO' : 'HOME')
              : 'NOT YET · ${missing.length} must-have${missing.length == 1 ? '' : 's'} left'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const TestModeBanner(padding: EdgeInsets.only(bottom: 12)),
          if (list.hasPhase(Phase.back))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SegmentedButton<Phase>(
                segments: const [
                  ButtonSegment(value: Phase.leave, label: Text('Leaving'), icon: Icon(Icons.logout_rounded)),
                  ButtonSegment(value: Phase.back, label: Text('Coming back'), icon: Icon(Icons.login_rounded)),
                ],
                selected: {_phase},
                onSelectionChanged: (s) => setState(() => _phase = s.first),
              ),
            ),
          // TIKO verdict panel: meme face while unsafe, normal face once safe.
          InkBox(
            color: v.safe ? kYellow : Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(children: [
              Tiko(v.mood, height: 108),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.headline,
                      key: const Key('verdictHeadline'),
                      style: TextStyle(
                          fontSize: 21, fontWeight: FontWeight.w900, color: v.safe ? kInk : kRed, height: 1.15)),
                  const SizedBox(height: 6),
                  Text(v.detail, style: const TextStyle(color: kInk)),
                  const SizedBox(height: 10),
                  Text('${list.doneCountFor(_phase)} of ${items.length} checked',
                      key: const Key('progressText'), style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
            child: Row(children: [
              Text(leaving ? 'Before you leave' : 'Bring back home', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              const _MustTag(),
              const SizedBox(width: 6),
              const Text('= blocks GO', style: TextStyle(fontSize: 12.5)),
            ]),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ItemTile(
                item: item,
                enabled: !c.saving,
                onToggle: () async {
                  final ok = await c.toggleItem(list.id, item.id);
                  if (!context.mounted) return;
                  if (!ok) showError(context, c.error ?? 'Could not save the change.', onRetry: c.retrySave);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MustTag extends StatelessWidget {
  const _MustTag();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(6)),
        child: const Text('MUST', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
      );
}

/// One item with an animated check box and strike-through when done.
class _ItemTile extends StatelessWidget {
  final ChecklistItem item;
  final bool enabled;
  final VoidCallback onToggle;
  const _ItemTile({required this.item, required this.enabled, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onToggle : null,
        child: Semantics(
          checked: item.done,
          label: item.mustHave ? '${item.text}, must-have' : item.text,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  color: item.done ? kInk : Colors.white,
                  border: Border.all(color: !item.done && item.mustHave ? kRed : kInk, width: 2.5),
                ),
                child: item.done ? Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary) : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        decoration: item.done ? TextDecoration.lineThrough : TextDecoration.none,
                        color: item.done ? scheme.onSurfaceVariant.withValues(alpha: 0.7) : scheme.onSurface,
                      ),
                  child: Text(item.text),
                ),
              ),
              if (item.mustHave) const _MustTag(),
            ]),
          ),
        ),
      ),
    );
  }
}
