import 'package:material_ui/material_ui.dart';

import 'data/checklist_repository.dart';
import 'screens/home_screen.dart';
import 'state/checklist_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = LocalChecklistRepository();
  final controller = ChecklistController(repo)..load();
  runApp(ListMinuteApp(controller: controller, repo: repo));
}

/// Makes the controller (and the repository, for the failure switch) available to every screen.
class AppScope extends InheritedNotifier<ChecklistController> {
  final LocalChecklistRepository repo;
  const AppScope({super.key, required ChecklistController controller, required this.repo, required super.child})
      : super(notifier: controller);

  static ChecklistController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static LocalChecklistRepository repoOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.repo;
}

/// List Minute "notebook" colours (own identity, not taken from any other app).
const Color kInk = Color(0xFF111111);
const Color kPaper = Color(0xFFFFFBE9);
const Color kYellow = Color(0xFFFFE27A);
const Color kRed = Color(0xFFE8584F);
const Color kBrand = kInk;

class ListMinuteApp extends StatelessWidget {
  final ChecklistController controller;
  final LocalChecklistRepository repo;
  const ListMinuteApp({super.key, required this.controller, required this.repo});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      repo: repo,
      child: MaterialApp(
        title: 'List Minute',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        themeMode: ThemeMode.light, // one fixed notebook look
        home: const HomeScreen(),
      ),
    );
  }
}

/// One place for the whole visual style: paper background, black ink outlines, yellow highlights.
ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: kYellow, brightness: Brightness.light).copyWith(
    primary: kInk,
    onPrimary: kPaper,
    primaryContainer: kYellow,
    onPrimaryContainer: kInk,
    secondaryContainer: kYellow,
    onSecondaryContainer: kInk,
    surface: kPaper,
    onSurface: kInk,
    outline: kInk,
    outlineVariant: kInk,
    error: const Color(0xFFC62828),
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme;
  const ink = BorderSide(color: kInk, width: 2);
  OutlineInputBorder border(BorderSide side) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: side);
  return base.copyWith(
    scaffoldBackgroundColor: kPaper,
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPaper,
      foregroundColor: kInk,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(ink),
      enabledBorder: border(ink),
      focusedBorder: border(const BorderSide(color: kInk, width: 3)),
      errorBorder: border(BorderSide(color: scheme.error, width: 2)),
      focusedErrorBorder: border(BorderSide(color: scheme.error, width: 3)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kInk,
        foregroundColor: kPaper,
        minimumSize: const Size(64, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: kInk)),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      backgroundColor: kYellow,
      foregroundColor: kInk,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: kInk, width: 2.5)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kPaper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: kInk, width: 2.5)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: ink),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: kInk,
      linearTrackColor: Color(0x22111111),
      circularTrackColor: Color(0x22111111),
    ),
    checkboxTheme: CheckboxThemeData(side: ink, fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? kInk : Colors.white)),
  );
}
