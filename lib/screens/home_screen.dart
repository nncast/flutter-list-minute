import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/checklist.dart';
import '../models/verdict.dart';
import '../state/checklist_controller.dart';
import '../widgets/feedback.dart';
import '../widgets/test_options.dart';
import '../widgets/tiko.dart';
import 'detail_screen.dart';
import 'editor_screen.dart';

/// Screen 1 – your leave checks (entry point of the workflow).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
        label: const Text('New check', style: TextStyle(fontWeight: FontWeight.w600)),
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
              child: Text('${_today()} · check before you leave',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          ),
          const SliverToBoxAdapter(child: TestModeBanner()),
          ...switch (c.status) {
            LoadStatus.idle || LoadStatus.loading => [
                const SliverFillRemaining(hasScrollBody: true, child: LoadingView(message: 'Loading your checks…')),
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
                    for (final l in c.lists.where((l) => l.awaitingReturn))
                      SliverToBoxAdapter(child: _ComingBackNote(list: l)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Text('Your checks', style: Theme.of(context).textTheme.titleMedium),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                      sliver: SliverList.separated(
                        itemCount: c.lists.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _CheckCard(list: c.lists[i]),
                      ),
                    ),
                  ],
          },
        ],
      ),
    );
  }
}

/// Totals across every check: how many safe exits vs "leave anyway".
class _SummaryCard extends StatelessWidget {
  final List<Checklist> lists;
  const _SummaryCard({required this.lists});

  @override
  Widget build(BuildContext context) {
    final safe = lists.fold<int>(0, (a, l) => a + l.safeLeaves);
    final unsafe = lists.fold<int>(0, (a, l) => a + l.unsafeLeaves);
    final total = safe + unsafe;
    final mood = total == 0
        ? TikoMood.front
        : unsafe == 0
            ? TikoMood.smug
            : unsafe > safe
                ? TikoMood.disappointed
                : TikoMood.raisedBrow;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkBox(
        color: kYellow,
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Safe exits', style: TextStyle(color: kInk, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(total == 0 ? 'none yet' : '$safe of $total',
                  key: const Key('safeExits'),
                  style: const TextStyle(color: kInk, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
              const SizedBox(height: 6),
              Text(
                total == 0
                    ? 'Tick your must-haves, then press GO.'
                    : unsafe == 0
                        ? 'You never left without your stuff. TIKO is proud.'
                        : 'You left anyway $unsafe ${unsafe == 1 ? 'time' : 'times'}. TIKO remembers.',
                style: const TextStyle(color: kInk),
              ),
            ]),
          ),
          Tiko(mood, height: 86),
        ]),
      ),
    );
  }
}

/// Note shown after leaving when the check has coming-back items.
class _ComingBackNote extends StatelessWidget {
  final Checklist list;
  const _ComingBackNote({required this.list});

  @override
  Widget build(BuildContext context) {
    final n = list.itemsFor(Phase.back).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Transform.rotate(
        angle: -0.015,
        child: InkBox(
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => DetailScreen(listId: list.id, phase: Phase.back))),
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('coming back from ${list.title}?', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text('$n ${n == 1 ? 'thing' : 'things'} to bring home.'),
                const SizedBox(height: 6),
                const Text('check now →',
                    style: TextStyle(fontWeight: FontWeight.w800, decoration: TextDecoration.underline)),
              ]),
            ),
            const Tiko(TikoMood.raisedBrow, height: 80),
          ]),
        ),
      ),
    );
  }
}

/// One leave check on the home screen.
class _CheckCard extends StatelessWidget {
  final Checklist list;
  const _CheckCard({required this.list});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    final v = verdictFor(list, Phase.leave);
    final missing = list.mustMissing(Phase.leave).length;
    final total = list.itemsFor(Phase.leave).length;
    return InkBox(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(listId: list.id))),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Tiko(v.mood, height: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(list.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(
                list.subject.isNotEmpty ? list.subject : 'no note',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ]),
          ),
          const SizedBox(width: 8),
          _StatusTag(safe: v.safe, missing: missing),
        ]),
        const SizedBox(height: 14),
        ProgressBar(value: list.progress, color: v.safe ? kInk : kRed),
        const SizedBox(height: 8),
        Row(children: [
          Text('${list.doneCount} of $total checked', style: muted.copyWith(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('${list.safeLeaves} safe ${list.safeLeaves == 1 ? 'exit' : 'exits'}', style: muted),
        ]),
        if (list.lastMissing.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(border: Border.all(color: kRed, width: 2), borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Tiko(TikoMood.disappointed, height: 30),
              const SizedBox(width: 8),
              Expanded(
                child: Text('last time you left without: ${list.lastMissing.join(', ').toLowerCase()}',
                    style: const TextStyle(color: kRed, fontWeight: FontWeight.w700, fontSize: 12.5)),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _StatusTag extends StatelessWidget {
  final bool safe;
  final int missing;
  const _StatusTag({required this.safe, required this.missing});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: safe ? kYellow : Colors.white,
          border: Border.all(color: safe ? kInk : kRed, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(safe ? 'SAFE' : '$missing left',
            style: TextStyle(color: safe ? kInk : kRed, fontWeight: FontWeight.w900, fontSize: 12.5)),
      );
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
          const Tiko(TikoMood.front, height: 150),
          const SizedBox(height: 22),
          Text('No checks yet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('TIKO is bored. Tap "New check" and list what you always forget.',
              textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
