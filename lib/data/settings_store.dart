import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({
    this.speechRate = 0.45,
    this.voiceName,
    this.soundEnabled = true,
    this.reducedMotion = false,
    this.soloBest = 0,
  });

  final double speechRate;
  final String? voiceName;
  final bool soundEnabled;
  final bool reducedMotion;
  final int soloBest;

  AppSettings copyWith({
    double? speechRate,
    String? voiceName,
    bool clearVoice = false,
    bool? soundEnabled,
    bool? reducedMotion,
    int? soloBest,
  }) {
    return AppSettings(
      speechRate: speechRate ?? this.speechRate,
      voiceName: clearVoice ? null : (voiceName ?? this.voiceName),
      soundEnabled: soundEnabled ?? this.soundEnabled,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      soloBest: soloBest ?? this.soloBest,
    );
  }
}

class SettingsStore {
  static const _rateKey = 'speechRate';
  static const _voiceKey = 'voiceName';
  static const _soundKey = 'soundEnabled';
  static const _motionKey = 'reducedMotion';
  static const _soloKey = 'soloBest';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      speechRate: prefs.getDouble(_rateKey) ?? 0.45,
      voiceName: prefs.getString(_voiceKey),
      soundEnabled: prefs.getBool(_soundKey) ?? true,
      reducedMotion: prefs.getBool(_motionKey) ?? false,
      soloBest: prefs.getInt(_soloKey) ?? 0,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_rateKey, settings.speechRate);
    if (settings.voiceName == null) {
      await prefs.remove(_voiceKey);
    } else {
      await prefs.setString(_voiceKey, settings.voiceName!);
    }
    await prefs.setBool(_soundKey, settings.soundEnabled);
    await prefs.setBool(_motionKey, settings.reducedMotion);
    await prefs.setInt(_soloKey, settings.soloBest);
  }
}
