enum HintLevel { none, spelling, firstLetter }

class ScoreInput {
  const ScoreInput({
    required this.correct,
    required this.hint,
    required this.cleanStreakBefore,
    required this.timerEnabled,
    required this.secondsLimit,
    required this.secondsUsed,
  });

  final bool correct;
  final HintLevel hint;
  final int cleanStreakBefore;
  final bool timerEnabled;
  final int secondsLimit;
  final int secondsUsed;
}

int scoreRound(ScoreInput input) {
  if (!input.correct) return 0;
  var points = switch (input.hint) {
    HintLevel.none => 10,
    HintLevel.spelling => 5,
    HintLevel.firstLetter => 3,
  };
  final clean = input.hint == HintLevel.none;
  if (clean && input.cleanStreakBefore >= 1) {
    points += 2;
  }
  if (clean &&
      input.timerEnabled &&
      input.secondsLimit > 0 &&
      input.secondsUsed * 2 <= input.secondsLimit) {
    points += 2;
  }
  return points;
}

int nextCleanStreak({
  required bool correct,
  required HintLevel hint,
  required int cleanStreakBefore,
}) {
  if (correct && hint == HintLevel.none) return cleanStreakBefore + 1;
  return 0;
}
