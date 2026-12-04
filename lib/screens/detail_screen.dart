import 'package:flutter/material.dart';

import '../main.dart';
import '../models/checklist.dart';
import '../widgets/feedback.dart';
import '../widgets/test_options.dart';
import '../widgets/tiko.dart';
import 'editor_screen.dart';

/// Screen 3 – open a checklist, tick items complete and see the updated progress (state change + visible result).
class DetailScreen extends StatelessWidget {
  final String listId;
  const DetailScreen({super.key, required this.listId});

  Future<void> _delete(BuildContext context, Checklist list) async {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error, size: 32),
        title: const Text('Delete checklist?'),
        content: Text('"${list.title}" will be removed.', textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size(100, 44),
            ),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final ok = await c.deleteChecklist(list.id);
    if (!context.mounted) return;
    if (ok) {
      showSuccess(context, 'Checklist deleted.');
      Navigator.pop(context);
    } else {
      showError(context, c.error ?? 'Could not delete.', onRetry: c.retrySave);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final list = c.byId(listId);
    final scheme = Theme.of(context).colorScheme;
    if (list == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('This checklist no longer exists.')));
    }
    const doneGreen = kInk;
    return Scaffold(
      appBar: AppBar(
        title: Text(list.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditorScreen(existing: list))),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, list),
          ),
          const TestOptionsButton(),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: c.saving ? const LinearProgressIndicator(minHeight: 3) : const SizedBox(height: 3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const TestModeBanner(padding: EdgeInsets.only(bottom: 12)),
          // Header: badge, subject, progress ring.
          InkBox(
            color: kYellow,
            padding: const EdgeInsets.all(20),
            child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Hero(tag: 'badge-${list.id}', child: ListBadge(label: list.title, size: 40)),
                      const SizedBox(width: 10),
                      if (list.subject.isNotEmpty)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: kInk, width: 2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(list.subject,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: scheme.onSecondaryContainer, fontWeight: FontWeight.w600, fontSize: 12.5)),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 16),
                    Text('${list.doneCount} of ${list.items.length} items done',
                        key: const Key('progressText'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Updated ${timeAgo(list.updatedAt)}',
                        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                  ]),
                ),
                const SizedBox(width: 12),
                ProgressRing(value: list.progress, size: 78, stroke: 8, color: kInk, trackColor: kInk.withValues(alpha: 0.15)),
              ]),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: list.isComplete
                ? Container(
                    key: const ValueKey('done'),
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: kInk, width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(children: [
                      Tiko(TikoMood.happy, height: 44),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('All items done – great study session!',
                            style: TextStyle(color: doneGreen, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  )
                : const SizedBox.shrink(key: ValueKey('open')),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
            child: Text('Items', style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final item in list.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ItemTile(
                item: item,
                enabled: !c.saving,
                onToggle: () async {
                  final wasComplete = list.isComplete;
                  final ok = await c.toggleItem(list.id, item.id);
                  if (!context.mounted) return;
                  if (!ok) {
                    showError(context, c.error ?? 'Could not save the change.', onRetry: c.retrySave);
                    return;
                  }
                  final now = c.byId(list.id);
                  // Last item ticked: chad TIKO says "nice.", then "lock in." if other lists are waiting.
                  if (!wasComplete && now != null && now.isComplete) await celebrateDone(context, now);
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// A checklist item with an animated round check and strike-through when done.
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
          label: item.text,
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
                  border: Border.all(color: kInk, width: 2.5),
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
            ]),
          ),
        ),
      ),
    );
  }
}
