import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import 'widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    return GameScaffold(
      title: 'Settings',
      onBack: () => controller.go(AppScreen.home),
      child: ListView(
        children: [
          const Text('Speech rate', style: TextStyle(color: cream, fontSize: 16)),
          Slider(
            value: settings.speechRate.clamp(0.2, 0.8),
            min: 0.2,
            max: 0.8,
            onChanged: (value) {
              controller.updateSettings(settings.copyWith(speechRate: value));
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sound', style: TextStyle(color: cream)),
            value: settings.soundEnabled,
            onChanged: (value) {
              controller.updateSettings(settings.copyWith(soundEnabled: value));
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reduced motion', style: TextStyle(color: cream)),
            value: settings.reducedMotion,
            onChanged: (value) {
              controller.updateSettings(settings.copyWith(reducedMotion: value));
            },
          ),
          const SizedBox(height: 8),
          const Text('Installed voice', style: TextStyle(color: cream)),
          const SizedBox(height: 8),
          if (controller.speaker.voices.isEmpty)
            const Text(
              'This device is using its default English voice.',
              style: TextStyle(color: gold),
            )
          else
            DropdownButton<String>(
              isExpanded: true,
              dropdownColor: felt,
              value: controller.speaker.voices.contains(settings.voiceName)
                  ? settings.voiceName
                  : null,
              hint: const Text(
                'Default voice',
                style: TextStyle(color: cream),
              ),
              items: [
                for (final voice in controller.speaker.voices)
                  DropdownMenuItem(
                    value: voice,
                    child: Text(voice, style: const TextStyle(color: cream)),
                  ),
              ],
              onChanged: (value) {
                controller.updateSettings(
                  settings.copyWith(voiceName: value, clearVoice: value == null),
                );
              },
            ),
        ],
      ),
    );
  }
}
