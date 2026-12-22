import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Reverse Way Guess',
      child: ListView(
        children: [
          const SizedBox(height: 12),
          const Text(
            'Say a word. Hear it backwards. Guess the original.',
            style: TextStyle(color: cream, fontSize: 22, height: 1.3),
          ),
          const SizedBox(height: 10),
          const Text(
            'Works offline. Speech stays on this device. No account and no paid API.',
            style: TextStyle(color: gold, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Pass and Play',
            onPressed: () => controller.go(AppScreen.setup),
          ),
          const SizedBox(height: 12),
          GhostButton(
            label: 'Solo',
            onPressed: controller.startSolo,
          ),
          const SizedBox(height: 12),
          GhostButton(
            label: 'How to Play',
            onPressed: () => controller.go(AppScreen.howToPlay),
          ),
          const SizedBox(height: 12),
          GhostButton(
            label: 'Settings',
            onPressed: () => controller.go(AppScreen.settings),
          ),
          if (controller.settings.soloBest > 0) ...[
            const SizedBox(height: 24),
            Text(
              'Solo best: ${controller.settings.soloBest}',
              style: const TextStyle(color: cream, fontSize: 16),
            ),
          ],
        ],
      ),
    );
  }
}
