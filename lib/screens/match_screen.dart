import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../game/match.dart';
import '../game/score.dart';
import 'widgets.dart';

class MatchScreen extends StatelessWidget {
  const MatchScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final match = controller.match;
    if (match == null) {
      return GameScaffold(
        title: 'Match',
        onBack: () => controller.go(AppScreen.home),
        child: const Text('No match is running.', style: TextStyle(color: cream)),
      );
    }
    switch (match.phase) {
      case MatchPhase.setWord:
        return _SetWord(controller: controller, match: match);
      case MatchPhase.curtain:
        return _Curtain(controller: controller, match: match);
      case MatchPhase.listen:
        return _Listen(controller: controller, match: match);
      case MatchPhase.reveal:
        return _Reveal(controller: controller, match: match);
      case MatchPhase.result:
        return _Result(controller: controller, match: match);
    }
  }
}

class _SetWord extends StatelessWidget {
  const _SetWord({required this.controller, required this.match});

  final AppController controller;
  final MatchState match;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Round ${match.roundIndex + 1} of ${match.config.totalRounds}',
      onBack: () => controller.go(AppScreen.home),
      child: ListView(
        children: [
          Text(
            '${match.setterName}, set a word',
            style: const TextStyle(color: cream, fontSize: 24),
          ),
          const SizedBox(height: 8),
          Text(
            '${match.guesserName} will guess it. Score: ${match.config.playerOne} ${match.scores[0]} · ${match.config.playerTwo} ${match.scores[1]}',
            style: const TextStyle(color: gold),
          ),
          const SizedBox(height: 18),
          _WordField(controller: controller, label: 'Secret word'),
          const SizedBox(height: 12),
          GhostButton(
            label: controller.listener.status.name == 'listening'
                ? 'Stop listening'
                : 'Say the word',
            onPressed: () async {
              if (controller.listener.status.name == 'listening') {
                await controller.stopListening();
              } else {
                await controller.listenOnce();
              }
            },
          ),
          const SizedBox(height: 12),
          if (!controller.confirming)
            PrimaryButton(label: 'Lock word', onPressed: controller.requestLockWord)
          else ...[
            Panel(
              child: Text(
                'Lock "${controller.draft}"? The other player must not see this.',
                style: const TextStyle(color: cream, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Confirm and hide',
              onPressed: controller.confirmLockWord,
            ),
          ],
          if (controller.formError != null) ...[
            const SizedBox(height: 12),
            Text(controller.formError!, style: const TextStyle(color: clay)),
          ],
        ],
      ),
    );
  }
}

class _Curtain extends StatelessWidget {
  const _Curtain({required this.controller, required this.match});

  final AppController controller;
  final MatchState match;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Pass the phone',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Text(
            '${match.guesserName}, take the phone.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: cream, fontSize: 26),
          ),
          const SizedBox(height: 12),
          const Text(
            'The word is hidden. Do not look back at the previous screen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: gold, fontSize: 16),
          ),
          const Spacer(),
          PrimaryButton(
            label: "I'm the other player",
            onPressed: controller.beginListen,
          ),
        ],
      ),
    );
  }
}

class _Listen extends StatelessWidget {
  const _Listen({required this.controller, required this.match});

  final AppController controller;
  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final secret = match.secret ?? '';
    return GameScaffold(
      title: '${match.guesserName} guesses',
      child: ListView(
        children: [
          Panel(
            child: Column(
              children: [
                const Text(
                  'Listen to the reversed word',
                  style: TextStyle(color: cream, fontSize: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  'Replays left: ${match.replaysLeft}',
                  style: const TextStyle(color: gold),
                ),
                if (match.config.timerEnabled)
                  Text(
                    'Time left: ${match.secondsLeft ?? match.config.timerSeconds}s',
                    style: const TextStyle(color: gold),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Replay',
            onPressed: match.replaysLeft > 0 ? controller.replayMatch : null,
          ),
          if (match.hint != HintLevel.none) ...[
            const SizedBox(height: 12),
            Text(
              match.hint == HintLevel.firstLetter
                  ? 'Hint: ${match.reversed} · starts with ${secret.isEmpty ? '' : secret[0]}'
                  : 'Hint: ${match.reversed}',
              style: const TextStyle(color: gold, fontSize: 18),
            ),
          ],
          if (match.config.hintsEnabled) ...[
            const SizedBox(height: 12),
            GhostButton(
              label: 'Show reversed spelling',
              onPressed: controller.showSpellingHint,
            ),
            const SizedBox(height: 8),
            GhostButton(
              label: 'Show first letter',
              onPressed: controller.showFirstLetterHint,
            ),
          ],
          if (!controller.speaker.available ||
              (controller.formError?.contains('Speech is unavailable') ??
                  false)) ...[
            const SizedBox(height: 8),
            GhostButton(
              label: 'Show reversed spelling',
              onPressed: controller.showSpellingHint,
            ),
          ],
          const SizedBox(height: 16),
          _WordField(controller: controller, label: 'Your guess'),
          const SizedBox(height: 12),
          GhostButton(
            label: controller.listener.status.name == 'listening'
                ? 'Stop listening'
                : 'Say the guess',
            onPressed: () async {
              if (controller.listener.status.name == 'listening') {
                await controller.stopListening();
              } else {
                await controller.listenOnce();
              }
            },
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: 'Submit guess', onPressed: controller.submitGuess),
          if (controller.formError != null) ...[
            const SizedBox(height: 12),
            Text(controller.formError!, style: const TextStyle(color: clay)),
          ],
        ],
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({required this.controller, required this.match});

  final AppController controller;
  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final reveal = match.lastReveal!;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          reveal.correct ? 'Correct' : 'Not this time',
          style: TextStyle(
            color: reveal.correct ? gold : clay,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Original: ${reveal.original}',
                  style: const TextStyle(color: cream, fontSize: 20)),
              const SizedBox(height: 8),
              Text('Reversed: ${reveal.reversed}',
                  style: const TextStyle(color: cream, fontSize: 20)),
              const SizedBox(height: 8),
              Text(
                '${reveal.guesserName} scored ${reveal.points}',
                style: const TextStyle(color: gold, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(label: 'Next round', onPressed: controller.nextRound),
      ],
    );
    return GameScaffold(
      title: 'Reveal',
      child: controller.settings.reducedMotion
          ? body
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.92, end: 1),
              duration: const Duration(milliseconds: 280),
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: body,
            ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.controller, required this.match});

  final AppController controller;
  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final tie = match.scores[0] == match.scores[1];
    return GameScaffold(
      title: 'Match over',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tie ? 'Tie game' : '${match.winnerLabel} wins',
            style: const TextStyle(color: cream, fontSize: 28),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Text(
              '${match.config.playerOne}: ${match.scores[0]}\n${match.config.playerTwo}: ${match.scores[1]}',
              style: const TextStyle(color: cream, fontSize: 20, height: 1.4),
            ),
          ),
          const Spacer(),
          PrimaryButton(label: 'Rematch', onPressed: controller.rematch),
          const SizedBox(height: 12),
          GhostButton(
            label: 'Home',
            onPressed: () => controller.go(AppScreen.home),
          ),
        ],
      ),
    );
  }
}

class _WordField extends StatefulWidget {
  const _WordField({required this.controller, required this.label});

  final AppController controller;
  final String label;

  @override
  State<_WordField> createState() => _WordFieldState();
}

class _WordFieldState extends State<_WordField> {
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.controller.draft);
  }

  @override
  void didUpdateWidget(covariant _WordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_text.text != widget.controller.draft) {
      _text.text = widget.controller.draft;
      _text.selection = TextSelection.collapsed(offset: _text.text.length);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _text,
      style: const TextStyle(color: cream, fontSize: 20),
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(color: gold),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: gold),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: cream),
        ),
      ),
      onChanged: widget.controller.setDraft,
    );
  }
}
