import 'package:material_ui/material_ui.dart';

import '../main.dart';

/// Whether the storage-failure simulation (Test 4) is on. Screens listen to it to show the test-mode state.
final ValueNotifier<bool> failureMode = ValueNotifier<bool>(false);

/// The ⋮ "Test options" menu. It is on every screen, so Test 4 and Test 5 can be switched
/// without leaving the screen (and without losing what was typed).
class TestOptionsButton extends StatelessWidget {
  const TestOptionsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.repoOf(context);
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<bool>(
      valueListenable: failureMode,
      builder: (context, on, _) => PopupMenuButton<String>(
        tooltip: 'Test options',
        icon: on ? Icon(Icons.science_rounded, color: scheme.error) : const Icon(Icons.more_vert_rounded),
        onSelected: (_) {
          repo.simulateFailure = !repo.simulateFailure;
          failureMode.value = repo.simulateFailure;
        },
        itemBuilder: (_) => [
          CheckedPopupMenuItem(
            value: 'fail',
            checked: repo.simulateFailure,
            child: const Text('Simulate storage failure'),
          ),
        ],
      ),
    );
  }
}

/// Red strip shown at the top of a screen while the failure simulation is on.
class TestModeBanner extends StatelessWidget {
  final EdgeInsets padding;
  const TestModeBanner({super.key, this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 12)});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<bool>(
      valueListenable: failureMode,
      builder: (context, on, _) => !on
          ? const SizedBox.shrink()
          : Padding(
              padding: padding,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Icon(Icons.science_outlined, color: scheme.onErrorContainer, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Test mode: storage failure is simulated',
                        style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
    );
  }
}
