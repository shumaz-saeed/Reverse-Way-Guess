import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import 'widgets.dart';

class SoloScreen extends StatelessWidget {
  const SoloScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final solo = controller.solo;
    if (solo == null) {
      return GameScaffold(
        title: 'Solo',
        onBack: () => controller.go(AppScreen.home),
        child: const Text('No solo round is running.', style: TextStyle(color: cream)),
      );
    }
    if (solo.finished) {
      return GameScaffold(
        title: 'Solo finished',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Score: ${solo.score}',
              style: const TextStyle(color: cream, fontSize: 28),
            ),
            const SizedBox(height: 8),
            Text(
              'Best: ${controller.settings.soloBest}',
              style: const TextStyle(color: gold, fontSize: 18),
            ),
            const Spacer(),
            PrimaryButton(label: 'Play again', onPressed: controller.startSolo),
            const SizedBox(height: 12),
            GhostButton(
              label: 'Home',
              onPressed: () => controller.go(AppScreen.home),
            ),
          ],
        ),
      );
    }
    return GameScaffold(
      title: 'Solo ${solo.round} of 5',
      onBack: () => controller.go(AppScreen.home),
      child: ListView(
        children: [
          Panel(
            child: Text(
              solo.revealed
                  ? 'Original: ${solo.secret}\nReversed: ${solo.reversed}'
                  : 'Listen, then guess the original word.',
              style: const TextStyle(color: cream, fontSize: 18, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          if (!solo.revealed) ...[
            PrimaryButton(
              label: 'Replay (${solo.replaysLeft} left)',
              onPressed: solo.replaysLeft > 0 ? controller.replaySolo : null,
            ),
            const SizedBox(height: 12),
            TextField(
              style: const TextStyle(color: cream, fontSize: 20),
              decoration: const InputDecoration(
                labelText: 'Your guess',
                labelStyle: TextStyle(color: gold),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: gold),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: cream),
                ),
              ),
              onChanged: controller.setDraft,
            ),
            const SizedBox(height: 12),
            GhostButton(
              label: 'Say the guess',
              onPressed: () async {
                await controller.listenOnce();
              },
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Submit guess',
              onPressed: controller.submitSoloGuess,
            ),
          ] else ...[
            Text(
              solo.lastCorrect == true
                  ? 'Correct. +${solo.lastPoints}'
                  : 'Missed. +0',
              style: const TextStyle(color: gold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: solo.round >= 5 ? 'See result' : 'Next word',
              onPressed: controller.nextSoloRound,
            ),
          ],
          if (controller.formError != null) ...[
            const SizedBox(height: 12),
            Text(controller.formError!, style: const TextStyle(color: clay)),
          ],
          const SizedBox(height: 16),
          Text(
            'Score: ${solo.score}',
            style: const TextStyle(color: cream, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
