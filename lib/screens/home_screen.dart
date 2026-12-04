import 'package:flutter/material.dart';

import '../main.dart';
import '../models/checklist.dart';
import '../state/checklist_controller.dart';
import '../widgets/feedback.dart';
import '../widgets/test_options.dart';
import '../widgets/tiko.dart';
import 'detail_screen.dart';
import 'editor_screen.dart';

/// Screen 1 – list of study checklists (entry point of the workflow).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String _today() {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final n = DateTime.now();
    return '${days[n.weekday - 1]}, ${months[n.month - 1]} ${n.day}';
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newChecklist'),
        onPressed: c.status == LoadStatus.ready
            ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditorScreen()))
            : null,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New checklist', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Row(mainAxisSize: MainAxisSize.min, children: [
              Image.asset('assets/tiko/front.png', height: 40, filterQuality: FilterQuality.none),
              const SizedBox(width: 8),
              const Text('List Minute'),
            ]),
            actions: const [TestOptionsButton(), SizedBox(width: 4)],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text('${_greeting()} · ${_today()}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          ),
          const SliverToBoxAdapter(child: TestModeBanner()),
          ...switch (c.status) {
            LoadStatus.idle || LoadStatus.loading => [
                const SliverFillRemaining(hasScrollBody: true, child: LoadingView(message: 'Loading your checklists…')),
              ],
            LoadStatus.error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(message: c.error ?? 'Something went wrong.', onRetry: c.load),
                ),
              ],
            LoadStatus.ready => c.lists.isEmpty
                ? [const SliverFillRemaining(hasScrollBody: false, child: EmptyView())]
                : [
                    SliverToBoxAdapter(child: _SummaryCard(lists: c.lists)),
                    if (c.lists.any(isOld))
                      SliverToBoxAdapter(
                          child: LockInNote(
                              old: c.lists.where(isOld).toList()..sort((a, b) => a.updatedAt.compareTo(b.updatedAt)))),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Row(children: [
                          Text('Your checklists', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(width: 8),
                          _Pill(text: '${c.lists.length}'),
                        ]),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                      sliver: SliverList.separated(
                        itemCount: c.lists.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _ChecklistCard(list: c.lists[i]),
                      ),
                    ),
                  ],
          },
        ],
      ),
    );
  }
}

/// Overall progress across every checklist.
class _SummaryCard extends StatelessWidget {
  final List<Checklist> lists;
  const _SummaryCard({required this.lists});

  @override
  Widget build(BuildContext context) {
    final total = lists.fold<int>(0, (a, l) => a + l.items.length);
    final done = lists.fold<int>(0, (a, l) => a + l.doneCount);
    final complete = lists.where((l) => l.isComplete).length;
    final value = total == 0 ? 0.0 : done / total;
    const ink = kInk;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkBox(
        color: kYellow,
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Study progress', style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('$done of $total items',
                  style: const TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _GlassChip(icon: Icons.layers_outlined, text: '${lists.length} ${lists.length == 1 ? 'list' : 'lists'}'),
                _GlassChip(icon: Icons.verified_outlined, text: '$complete complete'),
              ]),
            ]),
          ),
          const SizedBox(width: 12),
          ProgressRing(
            value: value,
            size: 84,
            stroke: 9,
            color: ink,
            trackColor: ink.withValues(alpha: 0.15),
            labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ]),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _GlassChip({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: kInk, width: 2)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: kInk),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: kInk, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
      );
}

class _Pill extends StatelessWidget {
  final String text;
  const _Pill({required this.text});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: 12.5)),
    );
  }
}

/// One checklist on the home screen.
class _ChecklistCard extends StatelessWidget {
  final Checklist list;
  const _ChecklistCard({required this.list});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    const doneGreen = kInk;
    final old = isOld(list);
    return InkBox(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(listId: list.id))),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Hero(tag: 'badge-${list.id}', child: ListBadge(label: list.title)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(list.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(
                    [if (list.subject.isNotEmpty) list.subject, 'Updated ${timeAgo(list.updatedAt)}'].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              list.isComplete
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: kYellow,
                        border: Border.all(color: kInk, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.check_circle_rounded, size: 16, color: doneGreen, semanticLabel: 'Complete'),
                        SizedBox(width: 4),
                        Text('Done', style: TextStyle(color: doneGreen, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ]),
                    )
                  : old
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              border: Border.all(color: kRed, width: 2), borderRadius: BorderRadius.circular(8)),
                          child: Text('${DateTime.now().difference(list.updatedAt).inDays}d',
                              style: const TextStyle(color: kRed, fontWeight: FontWeight.w900, fontSize: 12.5)),
                        )
                      : Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ]),
            const SizedBox(height: 16),
            ProgressBar(value: list.progress, color: list.isComplete ? doneGreen : null),
            const SizedBox(height: 8),
            Row(children: [
              Text('${list.doneCount} of ${list.items.length} done', style: muted.copyWith(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('${(list.progress * 100).round()}%', style: muted),
            ]),
          ]),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Tiko(TikoMood.sleepy, height: 150),
          const SizedBox(height: 22),
          Text('No checklists yet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('TIKO is bored. Tap "New checklist" to plan your study session.',
              textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
