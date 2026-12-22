import 'score.dart';

enum MatchPhase { setWord, curtain, listen, reveal, result }

class MatchConfig {
  const MatchConfig({
    required this.playerOne,
    required this.playerTwo,
    this.roundsPerPlayer = 5,
    this.timerSeconds = 0,
    this.hintsEnabled = false,
  });

  final String playerOne;
  final String playerTwo;
  final int roundsPerPlayer;
  final int timerSeconds;
  final bool hintsEnabled;

  int get totalRounds => roundsPerPlayer * 2;
  bool get timerEnabled => timerSeconds > 0;
}

class RoundReveal {
  const RoundReveal({
    required this.original,
    required this.reversed,
    required this.guess,
    required this.correct,
    required this.points,
    required this.guesserName,
  });

  final String original;
  final String reversed;
  final String guess;
  final bool correct;
  final int points;
  final String guesserName;
}

class MatchState {
  MatchState({
    required this.config,
    this.roundIndex = 0,
    this.phase = MatchPhase.setWord,
    List<int>? scores,
    List<int>? cleanStreaks,
    Set<String>? usedWords,
    this.secret,
    this.reversed,
    this.hint = HintLevel.none,
    this.replaysLeft = 3,
    this.secondsLeft,
    this.lastReveal,
  }) : scores = scores ?? [0, 0],
       cleanStreaks = cleanStreaks ?? [0, 0],
       usedWords = usedWords ?? <String>{};

  final MatchConfig config;
  final int roundIndex;
  final MatchPhase phase;
  final List<int> scores;
  final List<int> cleanStreaks;
  final Set<String> usedWords;
  final String? secret;
  final String? reversed;
  final HintLevel hint;
  final int replaysLeft;
  final int? secondsLeft;
  final RoundReveal? lastReveal;

  int get setterIndex => roundIndex.isEven ? 0 : 1;
  int get guesserIndex => 1 - setterIndex;

  String get setterName =>
      setterIndex == 0 ? config.playerOne : config.playerTwo;
  String get guesserName =>
      guesserIndex == 0 ? config.playerOne : config.playerTwo;

  bool get isFinished => phase == MatchPhase.result;

  String get winnerLabel {
    if (scores[0] == scores[1]) return 'Tie';
    return scores[0] > scores[1] ? config.playerOne : config.playerTwo;
  }

  MatchState copyWith({
    int? roundIndex,
    MatchPhase? phase,
    List<int>? scores,
    List<int>? cleanStreaks,
    Set<String>? usedWords,
    String? secret,
    String? reversed,
    HintLevel? hint,
    int? replaysLeft,
    int? secondsLeft,
    RoundReveal? lastReveal,
    bool clearSecret = false,
    bool clearReveal = false,
  }) {
    return MatchState(
      config: config,
      roundIndex: roundIndex ?? this.roundIndex,
      phase: phase ?? this.phase,
      scores: scores ?? List<int>.from(this.scores),
      cleanStreaks: cleanStreaks ?? List<int>.from(this.cleanStreaks),
      usedWords: usedWords ?? Set<String>.from(this.usedWords),
      secret: clearSecret ? null : (secret ?? this.secret),
      reversed: clearSecret ? null : (reversed ?? this.reversed),
      hint: hint ?? this.hint,
      replaysLeft: replaysLeft ?? this.replaysLeft,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      lastReveal: clearReveal ? null : (lastReveal ?? this.lastReveal),
    );
  }
}

MatchState lockWord(MatchState state, String word, String reversed) {
  final used = Set<String>.from(state.usedWords)..add(word);
  return state.copyWith(
    secret: word,
    reversed: reversed,
    usedWords: used,
    phase: MatchPhase.curtain,
    hint: HintLevel.none,
    replaysLeft: 3,
    secondsLeft: state.config.timerEnabled ? state.config.timerSeconds : null,
    clearReveal: true,
  );
}

MatchState openListen(MatchState state) {
  return state.copyWith(phase: MatchPhase.listen);
}

MatchState applyHint(MatchState state, HintLevel hint) {
  if (!state.config.hintsEnabled) return state;
  if (hint == HintLevel.firstLetter && state.hint == HintLevel.none) {
    return state.copyWith(hint: HintLevel.spelling);
  }
  if (hint.index > state.hint.index) {
    return state.copyWith(hint: hint);
  }
  return state;
}

MatchState useReplay(MatchState state) {
  if (state.replaysLeft <= 0) return state;
  return state.copyWith(replaysLeft: state.replaysLeft - 1);
}

MatchState tickTimer(MatchState state) {
  if (!state.config.timerEnabled || state.secondsLeft == null) return state;
  final next = state.secondsLeft! - 1;
  return state.copyWith(secondsLeft: next < 0 ? 0 : next);
}

MatchState finishGuess(
  MatchState state, {
  required String guess,
  required bool correct,
  required int secondsUsed,
}) {
  final guesser = state.guesserIndex;
  final points = scoreRound(
    ScoreInput(
      correct: correct,
      hint: state.hint,
      cleanStreakBefore: state.cleanStreaks[guesser],
      timerEnabled: state.config.timerEnabled,
      secondsLimit: state.config.timerSeconds,
      secondsUsed: secondsUsed,
    ),
  );
  final scores = List<int>.from(state.scores);
  scores[guesser] += points;
  final streaks = List<int>.from(state.cleanStreaks);
  streaks[guesser] = nextCleanStreak(
    correct: correct,
    hint: state.hint,
    cleanStreakBefore: state.cleanStreaks[guesser],
  );
  return state.copyWith(
    scores: scores,
    cleanStreaks: streaks,
    phase: MatchPhase.reveal,
    lastReveal: RoundReveal(
      original: state.secret ?? '',
      reversed: state.reversed ?? '',
      guess: guess,
      correct: correct,
      points: points,
      guesserName: state.guesserName,
    ),
  );
}

MatchState advanceAfterReveal(MatchState state) {
  final nextRound = state.roundIndex + 1;
  if (nextRound >= state.config.totalRounds) {
    return state.copyWith(
      phase: MatchPhase.result,
      clearSecret: true,
    );
  }
  return state.copyWith(
    roundIndex: nextRound,
    phase: MatchPhase.setWord,
    hint: HintLevel.none,
    replaysLeft: 3,
    clearSecret: true,
    clearReveal: true,
  );
}
