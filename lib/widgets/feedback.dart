import 'package:material_ui/material_ui.dart';

import 'tiko.dart';

/// Shared loading / error / message widgets so every screen gives the same feedback.

/// Loading state: a spinner with a message, plus soft pulsing placeholder cards.
class LoadingView extends StatefulWidget {
  final String message;
  const LoadingView({super.key, required this.message});
  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: scheme.onSurface.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(children: [
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.4)),
          const SizedBox(width: 12),
          Flexible(child: Text(widget.message, style: Theme.of(context).textTheme.bodyMedium)),
        ]),
        const SizedBox(height: 20),
        FadeTransition(
          opacity: Tween(begin: 0.45, end: 1.0).animate(_pulse),
          child: Column(children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(children: [
                      bar(48, 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          bar(160, 14),
                          const SizedBox(height: 10),
                          bar(100, 10),
                          const SizedBox(height: 14),
                          bar(double.infinity, 8),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ],
    );
  }
}

/// Error state with a clear explanation and a Retry button.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Tiko(TikoMood.disappointed, height: 130),
          const SizedBox(height: 20),
          Text('Something went wrong', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry')),
        ]),
      ),
    );
  }
}

/// Circular progress ring with the percentage in the middle.
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Color? trackColor;
  final TextStyle? labelStyle;
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 7,
    this.color,
    this.trackColor,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Stack(fit: StackFit.expand, children: [
          CircularProgressIndicator(
            value: v,
            strokeWidth: stroke,
            strokeCap: StrokeCap.round,
            color: color ?? scheme.primary,
            backgroundColor: trackColor ?? scheme.primary.withValues(alpha: 0.12),
          ),
          Center(
            child: Text(
              '${(v * 100).round()}%',
              style: labelStyle ?? Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Rounded, animated progress bar.
class ProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  const ProgressBar({super.key, required this.value, this.height = 8, this.color});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: height, color: color),
        ),
      );
}

/// Coloured rounded-square badge with the first letter of a checklist.
class ListBadge extends StatelessWidget {
  final String label;
  final double size;
  const ListBadge({super.key, required this.label, this.size = 48});

  static const _palette = [
    Color(0xFF111111),
    Color(0xFF3D5AFE),
    Color(0xFFE76F51),
    Color(0xFF8E44AD),
    Color(0xFF0288D1),
    Color(0xFFC9900E),
  ];

  static Color colorFor(String label) {
    final sum = label.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palette[sum % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final c = colorFor(label);
    final letter = label.trim().isEmpty ? '?' : label.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        border: Border.all(color: const Color(0xFF111111), width: 2),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(letter, style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: size * 0.42)),
    );
  }
}

/// "5 min ago" style text.
String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays < 7) return '${d.inDays} d ago';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[t.month - 1]} ${t.day}';
}

void _snack(BuildContext context, SnackBar bar) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(bar);
}

Widget _snackRow(IconData icon, String message) => Row(children: [
      Icon(icon, color: Colors.white, size: 22),
      const SizedBox(width: 12),
      Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
    ]);

void showInfo(BuildContext context, String message) => _snack(
      context,
      SnackBar(content: _snackRow(Icons.info_outline_rounded, message), backgroundColor: const Color(0xFF111111)),
    );

void showSuccess(BuildContext context, String message) => _snack(
      context,
      SnackBar(content: _snackRow(Icons.check_circle_rounded, message), backgroundColor: const Color(0xFF2E7D32)),
    );

void showError(BuildContext context, String message, {VoidCallback? onRetry}) => _snack(
      context,
      SnackBar(
        content: _snackRow(Icons.error_outline_rounded, message),
        backgroundColor: const Color(0xFFC62828),
        duration: const Duration(seconds: 6),
        action: onRetry == null ? null : SnackBarAction(label: 'Retry', textColor: Colors.white, onPressed: onRetry),
      ),
    );
