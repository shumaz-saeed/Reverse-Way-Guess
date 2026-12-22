import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import 'widgets.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Player 1 types or says one real word, then locks it.',
      'Pass the phone. The word stays hidden.',
      'Player 2 hears the letters reversed. garden is spoken as nedrag.',
      'Player 2 guesses the original word. Then the roles swap.',
    ];
    return GameScaffold(
      title: 'How to play',
      onBack: () => controller.go(AppScreen.home),
      child: ListView(
        children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Panel(
                child: Text(
                  '${i + 1}. ${steps[i]}',
                  style: const TextStyle(color: cream, fontSize: 17, height: 1.35),
                ),
              ),
            ),
          const Text(
            'A clean guess scores 10. The game never needs the internet.',
            style: TextStyle(color: gold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
