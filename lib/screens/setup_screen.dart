import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../game/match.dart';
import 'widgets.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _one = TextEditingController();
  final _two = TextEditingController();
  int _rounds = 5;
  int _timer = 0;
  bool _hints = false;

  @override
  void dispose() {
    _one.dispose();
    _two.dispose();
    super.dispose();
  }

  bool get _ready =>
      _one.text.trim().isNotEmpty && _two.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Match setup',
      onBack: () => widget.controller.go(AppScreen.home),
      child: ListView(
        children: [
          TextField(
            controller: _one,
            style: const TextStyle(color: cream),
            decoration: _decoration('Player 1 name'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _two,
            style: const TextStyle(color: cream),
            decoration: _decoration('Player 2 name'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          const Text('Rounds per player', style: TextStyle(color: cream)),
          Slider(
            value: _rounds.toDouble(),
            min: 1,
            max: 8,
            divisions: 7,
            label: '$_rounds',
            onChanged: (value) => setState(() => _rounds = value.round()),
          ),
          const Text('Timer', style: TextStyle(color: cream)),
          Wrap(
            spacing: 8,
            children: [
              for (final seconds in [0, 20, 30, 45])
                ChoiceChip(
                  label: Text(seconds == 0 ? 'Off' : '${seconds}s'),
                  selected: _timer == seconds,
                  onSelected: (_) => setState(() => _timer = seconds),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hints', style: TextStyle(color: cream)),
            subtitle: const Text(
              'Off by default. A hint lowers the points for that round.',
              style: TextStyle(color: gold),
            ),
            value: _hints,
            onChanged: (value) => setState(() => _hints = value),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Start match',
            onPressed: !_ready
                ? null
                : () => widget.controller.startMatch(
                    MatchConfig(
                      playerOne: _one.text.trim(),
                      playerTwo: _two.text.trim(),
                      roundsPerPlayer: _rounds,
                      timerSeconds: _timer,
                      hintsEnabled: _hints,
                    ),
                  ),
          ),
          if (!_ready)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Enter both names to start.',
                style: TextStyle(color: gold),
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: gold),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: gold),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: cream),
      ),
    );
  }
}
