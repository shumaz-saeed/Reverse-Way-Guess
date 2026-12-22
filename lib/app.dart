import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'screens/home_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'screens/match_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/solo_screen.dart';
import 'screens/widgets.dart';

class ReverseWayApp extends StatefulWidget {
  const ReverseWayApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<ReverseWayApp> createState() => _ReverseWayAppState();
}

class _ReverseWayAppState extends State<ReverseWayApp> {
  late final AppController controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    controller = widget.controller ?? AppController();
    controller.addListener(_refresh);
    if (widget.controller == null) {
      controller.boot();
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    controller.removeListener(_refresh);
    if (_ownsController) controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reverse Way Guess',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: switch (controller.screen) {
        AppScreen.loading => const GameScaffold(
          title: 'Reverse Way Guess',
          child: Center(child: CircularProgressIndicator()),
        ),
        AppScreen.loadError => GameScaffold(
          title: 'Reverse Way Guess',
          child: Text(
            controller.loadError ?? 'The word list could not load.',
            style: const TextStyle(color: cream, fontSize: 18),
          ),
        ),
        AppScreen.home => HomeScreen(controller: controller),
        AppScreen.setup => SetupScreen(controller: controller),
        AppScreen.howToPlay => HowToPlayScreen(controller: controller),
        AppScreen.settings => SettingsScreen(controller: controller),
        AppScreen.match => MatchScreen(controller: controller),
        AppScreen.solo => SoloScreen(controller: controller),
      },
    );
  }
}
