import 'src/shared/widgets/artwork.dart'
    if (dart.library.js_interop) 'src/shared/widgets/artwork_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'src/features/quests/data/quest_model.dart';
import 'src/features/quests/data/quest_photo.dart';
import 'src/features/settings/logic/settings_provider.dart';
import 'src/shared/widgets/nav_scaffold.dart';
import 'src/shared/widgets/mode_palette.dart';
import 'src/features/quests/logic/quest_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final item in [
      ('DM Sans', 'DMSans-OFL'),
      ('Amiri Quran', 'Amiri-OFL'),
      ('Manrope', 'Manrope-OFL'),
      ('Skiper UI', 'Skiper-UI'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        item.$1,
      ], await rootBundle.loadString('assets/${item.$2}.txt'));
    }
  });
  runApp(const ProviderScope(child: Bootstrap()));
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  Future<void> open() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(QuestModelAdapter());
    await Hive.openBox<QuestModel>('quests');
    await Hive.openBox('stats');
    await Hive.openLazyBox<Uint8List>(photoBoxName);
    final preferences = await Hive.openBox('settings');
    if (!mounted) return;
    final theme = preferences.get('themeMode', defaultValue: 'system');
    final dark =
        theme == 'dark' ||
        theme == 'system' &&
            View.of(context).platformDispatcher.platformBrightness ==
                Brightness.dark;
    final journal = Hive.box('stats').get(QuestNotifier.key) as Map?;
    final islamic = journal?['islamic'] != false;
    final impact = journal?['impact'] == true;
    final hero =
        (impact
                ? ModePalette.violet
                : islamic
                ? ModePalette.north
                : ModePalette.summit)
            .scene(dark);
    final art = impact
        ? 'community'
        : islamic
        ? 'faith'
        : 'outings';
    await Future.wait([
      for (final name in [hero, art, 'mark'])
        precacheImage(artwork('assets/ui/$name.webp'), context),
    ]).timeout(const Duration(milliseconds: 1200), onTimeout: () => []);
  }

  late Future<void> ready = open();
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: ready,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Sidequest could not open local storage.'),
                  TextButton(
                    onPressed: () => setState(() => ready = open()),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const _Opening();
      }
      return const SidequestApp();
    },
  );
}

class SidequestApp extends ConsumerWidget {
  const SidequestApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(questProvider.select((s) => s.board));
    final palette = ref.watch(sectionProvider) == 0
        ? board.palette
        : ModePalette.graphite;
    return MaterialApp(
      themeAnimationDuration: Duration.zero,
      title: 'Sidequest',
      debugShowCheckedModeBanner: false,
      themeMode: ref.watch(themeProvider),
      theme: _buildTheme(false, palette),
      darkTheme: _buildTheme(true, palette),
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(
          builder: (_) => const NavScaffold(),
          settings: const RouteSettings(name: '/'),
        ),
      ],
      onGenerateRoute: (settings) => MaterialPageRoute(
        builder: (_) => const NavScaffold(),
        settings: settings,
      ),
    );
  }

  ThemeData _buildTheme(bool dark, ModePalette p) {
    final text = dark ? Color.lerp(p.light, Colors.white, .87)! : p.deep;
    final background = p.paper(dark);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: p.mid,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: dark ? p.highlight : p.accent,
          onPrimary: dark ? p.deep : Colors.white,
          primaryContainer: p == ModePalette.graphite && !dark
              ? const Color(0xffd1d4dc)
              : dark
              ? p.shade
              : Color.lerp(p.light, Colors.white, .45),
          secondaryContainer: p.accent,
          onSecondaryContainer: Colors.white,
          surface: dark ? Color.lerp(background, p.mid, .085) : Colors.white,
          onSurface: text,
          onSurfaceVariant: Color.lerp(text, background, dark ? .23 : .29),
        );
    return ThemeData(
      colorScheme: scheme,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: background,
      fontFamily: 'DMSans',
      typography: Typography.material2021(colorScheme: scheme),
      splashFactory: NoSplash.splashFactory,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: background,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}

class _Opening extends StatelessWidget {
  const _Opening();
  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final color = dark ? const Color(0xff176239) : const Color(0xffb9ec8a);
    return ColoredBox(
      color: dark ? const Color(0xff05231a) : const Color(0xfff2fbe9),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            FractionallySizedBox(
              widthFactor: .72,
              child: Container(
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .6),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            const Spacer(),
            Expanded(
              flex: 10,
              child: FractionallySizedBox(
                widthFactor: .75,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withValues(alpha: .14)],
                      ),
                      borderRadius: BorderRadius.circular(36),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
