import 'dart:async';

import 'package:flutter/foundation.dart';

import 'data/dictionary.dart';
import 'data/settings_store.dart';
import 'game/match.dart';
import 'game/reverse.dart';
import 'game/score.dart';
import 'game/validate.dart';
import 'speech/listener.dart';
import 'speech/speaker.dart';

enum AppScreen {
  loading,
  loadError,
  home,
  setup,
  howToPlay,
  settings,
  match,
  solo,
}

class SoloState {
  SoloState({
    required this.secret,
    required this.reversed,
    this.score = 0,
    this.round = 1,
    this.hint = HintLevel.none,
    this.replaysLeft = 3,
    this.revealed = false,
    this.lastCorrect,
    this.lastPoints = 0,
    this.finished = false,
  });

  final String secret;
  final String reversed;
  final int score;
  final int round;
  final HintLevel hint;
  final int replaysLeft;
  final bool revealed;
  final bool? lastCorrect;
  final int lastPoints;
  final bool finished;

  SoloState copyWith({
    String? secret,
    String? reversed,
    int? score,
    int? round,
    HintLevel? hint,
    int? replaysLeft,
    bool? revealed,
    bool? lastCorrect,
    int? lastPoints,
    bool? finished,
  }) {
    return SoloState(
      secret: secret ?? this.secret,
      reversed: reversed ?? this.reversed,
      score: score ?? this.score,
      round: round ?? this.round,
      hint: hint ?? this.hint,
      replaysLeft: replaysLeft ?? this.replaysLeft,
      revealed: revealed ?? this.revealed,
      lastCorrect: lastCorrect ?? this.lastCorrect,
      lastPoints: lastPoints ?? this.lastPoints,
      finished: finished ?? this.finished,
    );
  }
}

class AppController extends ChangeNotifier {
  AppController({
    Dictionary? dictionary,
    SettingsStore? store,
    Speaker? speaker,
    VoiceListener? listener,
  }) : _dictionary = dictionary,
       _store = store ?? SettingsStore(),
       speaker = speaker ?? Speaker(),
       listener = listener ?? VoiceListener();

  Dictionary? _dictionary;
  final SettingsStore _store;
  final Speaker speaker;
  final VoiceListener listener;

  AppScreen screen = AppScreen.loading;
  String? loadError;
  AppSettings settings = const AppSettings();
  MatchState? match;
  SoloState? solo;
  String draft = '';
  String? formError;
  bool confirming = false;
  Timer? _timer;
  DateTime? _listenStarted;

  Dictionary get dictionary {
    final value = _dictionary;
    if (value == null) {
      throw StateError('Dictionary is not loaded.');
    }
    return value;
  }

  Future<void> boot() async {
    screen = AppScreen.loading;
    notifyListeners();
    try {
      settings = await _store.load();
      _dictionary ??= await Dictionary.load();
      await speaker.init(
        rate: settings.speechRate,
        voiceName: settings.voiceName,
      );
      screen = AppScreen.home;
    } catch (_) {
      loadError = 'The word list could not load. Restart the app.';
      screen = AppScreen.loadError;
    }
    notifyListeners();
  }

  void go(AppScreen next) {
    _stopTimer();
    screen = next;
    formError = null;
    draft = '';
    confirming = false;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    settings = next;
    await _store.save(settings);
    await speaker.apply(rate: settings.speechRate, voiceName: settings.voiceName);
    notifyListeners();
  }

  void startMatch(MatchConfig config) {
    match = MatchState(config: config);
    solo = null;
    draft = '';
    formError = null;
    confirming = false;
    screen = AppScreen.match;
    notifyListeners();
  }

  void setDraft(String value) {
    draft = value;
    formError = null;
    notifyListeners();
  }

  void requestLockWord() {
    final current = match;
    if (current == null) return;
    final check = validateSetterWord(
      draft,
      dictionary: dictionary.words,
      usedWords: current.usedWords,
    );
    if (!check.isOk) {
      formError = issueMessage(check.issue!);
      confirming = false;
      notifyListeners();
      return;
    }
    draft = check.word!;
    confirming = true;
    formError = null;
    notifyListeners();
  }

  void confirmLockWord() {
    final current = match;
    if (current == null || !confirming) return;
    match = lockWord(current, draft, reverseWord(draft));
    draft = '';
    confirming = false;
    notifyListeners();
  }

  Future<void> beginListen() async {
    final current = match;
    if (current == null) return;
    match = openListen(current);
    draft = '';
    formError = null;
    _listenStarted = DateTime.now();
    notifyListeners();
    await speakSecret();
    _startTimer();
  }

  Future<void> speakSecret() async {
    final reversed = match?.reversed ?? solo?.reversed;
    if (reversed == null) return;
    if (!settings.soundEnabled) return;
    final ok = await speaker.speak(reversed);
    if (!ok) {
      formError =
          'Speech is unavailable on this device. You can show the reversed spelling for this round.';
      notifyListeners();
    }
  }

  Future<void> replayMatch() async {
    final current = match;
    if (current == null || current.replaysLeft <= 0) return;
    match = useReplay(current);
    notifyListeners();
    await speakSecret();
  }

  void showSpellingHint() {
    final current = match;
    if (current == null) return;
    if (!speaker.available || formError != null) {
      match = current.copyWith(hint: HintLevel.spelling);
    } else {
      match = applyHint(current, HintLevel.spelling);
    }
    notifyListeners();
  }

  void showFirstLetterHint() {
    final current = match;
    if (current == null) return;
    match = applyHint(current, HintLevel.firstLetter);
    notifyListeners();
  }

  void submitGuess() {
    final current = match;
    if (current == null || current.secret == null) return;
    final guess = draft.trim();
    if (guess.isEmpty) {
      formError = 'Type or say your guess, then tap Submit guess.';
      notifyListeners();
      return;
    }
    _stopTimer();
    final elapsed = _elapsedSeconds(current.config.timerSeconds);
    final timedOut =
        current.config.timerEnabled && (current.secondsLeft ?? 1) <= 0;
    match = finishGuess(
      current,
      guess: guess,
      correct: !timedOut && guessesMatch(guess, current.secret!),
      secondsUsed: elapsed,
    );
    draft = '';
    formError = null;
    notifyListeners();
  }

  void timeoutGuess() {
    final current = match;
    if (current == null || current.phase != MatchPhase.listen) return;
    _stopTimer();
    match = finishGuess(
      current,
      guess: '',
      correct: false,
      secondsUsed: current.config.timerSeconds,
    );
    notifyListeners();
  }

  void nextRound() {
    final current = match;
    if (current == null) return;
    match = advanceAfterReveal(current);
    draft = '';
    formError = null;
    notifyListeners();
  }

  void rematch() {
    final current = match;
    if (current == null) return;
    startMatch(current.config);
  }

  void startSolo() {
    final word = dictionary.drawSoloWord();
    solo = SoloState(secret: word, reversed: reverseWord(word));
    match = null;
    draft = '';
    formError = null;
    screen = AppScreen.solo;
    notifyListeners();
    speakSecret();
  }

  Future<void> replaySolo() async {
    final current = solo;
    if (current == null || current.replaysLeft <= 0 || current.revealed) return;
    solo = current.copyWith(replaysLeft: current.replaysLeft - 1);
    notifyListeners();
    await speakSecret();
  }

  void submitSoloGuess() {
    final current = solo;
    if (current == null || current.revealed) return;
    final guess = draft.trim();
    if (guess.isEmpty) {
      formError = 'Type or say your guess, then tap Submit guess.';
      notifyListeners();
      return;
    }
    final correct = guessesMatch(guess, current.secret);
    final points = scoreRound(
      ScoreInput(
        correct: correct,
        hint: current.hint,
        cleanStreakBefore: 0,
        timerEnabled: false,
        secondsLimit: 0,
        secondsUsed: 0,
      ),
    );
    solo = current.copyWith(
      revealed: true,
      lastCorrect: correct,
      lastPoints: points,
      score: current.score + points,
    );
    draft = '';
    formError = null;
    notifyListeners();
  }

  Future<void> nextSoloRound() async {
    final current = solo;
    if (current == null) return;
    if (current.round >= 5) {
      final best = current.score > settings.soloBest
          ? current.score
          : settings.soloBest;
      await updateSettings(settings.copyWith(soloBest: best));
      solo = current.copyWith(finished: true);
      notifyListeners();
      return;
    }
    final word = dictionary.drawSoloWord();
    solo = SoloState(
      secret: word,
      reversed: reverseWord(word),
      score: current.score,
      round: current.round + 1,
    );
    draft = '';
    notifyListeners();
    await speakSecret();
  }

  Future<void> listenOnce() async {
    await listener.start();
    notifyListeners();
  }

  Future<void> stopListening() async {
    final spoken = firstSpokenWord(await listener.stop());
    if (spoken.isNotEmpty) {
      draft = spoken;
    } else if (listener.message != null) {
      formError = listener.message;
    }
    notifyListeners();
  }

  void _startTimer() {
    _stopTimer();
    final current = match;
    if (current == null || !current.config.timerEnabled) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final state = match;
      if (state == null || state.phase != MatchPhase.listen) {
        _stopTimer();
        return;
      }
      match = tickTimer(state);
      notifyListeners();
      if ((match?.secondsLeft ?? 1) <= 0) {
        timeoutGuess();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  int _elapsedSeconds(int limit) {
    final started = _listenStarted;
    if (started == null) return 0;
    final used = DateTime.now().difference(started).inSeconds;
    if (limit <= 0) return used;
    return used.clamp(0, limit);
  }

  @override
  void dispose() {
    _stopTimer();
    speaker.stop();
    super.dispose();
  }
}
