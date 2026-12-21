# Reverse Way Guess — agent build plan

This is the implementation plan. Follow it in order. Ship one phase, verify it, then start the next. Do not add accounts, a server, online multiplayer, or a second UI framework.

## Product

**Reverse Way Guess** is a same-phone party game.

1. Player 1 enters one word by voice or keyboard and confirms it.
2. The app reverses every letter. `garden` becomes `nedrag`. `table` becomes `elbat`.
3. Text-to-speech speaks the reversed spelling as a word. Player 2 does not see the original or the reversal.
4. Player 2 guesses the original by voice or keyboard.
5. The round reveals both forms, awards points, and the roles swap.

v1 is offline and on-device. The secret word never leaves the phone.

## Locked rules

- One token, 3 to 12 letters, English letters only. Reject spaces, hyphens, numbers, and emoji.
- Normalize to lowercase before reverse, dictionary lookup, and guess comparison.
- The word must be in the bundled dictionary.
- Reject palindromes such as `kayak`. The reversal gives the answer away.
- Reject a word already used in the current match.
- Speech input always shows a transcript. The player taps **Lock word** or **Submit guess** before it counts.
- The listener may replay the spoken reversal. Cap replays at 3 once voice is in.
- One official guess per round.
- Default speech rate is slightly slow so consonant clusters stay clear.
- TTS pronounces the reversed spelling. It does not spell the letters unless a later hint is added and the player asks for it.

## Scoring

Only the guesser scores. Roles swap every round.

| Result | Points |
| --- | --- |
| Correct, no hint | 10 |
| Correct after the reversed spelling is shown | 5 |
| Correct after the first letter is also shown | 3 |
| Miss | 0 |
| Streak of 2 or more clean solves | +2 for each extra clean solve |

Optional timer: 20, 30, or 45 seconds. A clean solve in the first half of the clock adds +2. Default match length is 5 rounds per player. Higher score wins. A tie is a tie.

Hints stay off unless match setup turns them on. The first playable build has no hints.

## Screens

Build these screens. Cover empty, loading, and error states on each one that needs them.

1. **Home.** Title, Pass and Play, Solo, How to Play.
2. **Match setup.** Two names, rounds per player, timer on or off, hints off by default.
3. **Set word.** Mic, text field, transcript, **Lock word**, and a plain validation message.
4. **Pass curtain.** Clears the secret from the screen. One action: **I'm the other player**.
5. **Listen and guess.** Replay, replays left, guess field, mic, submit. Hint buttons only if hints are enabled.
6. **Reveal.** Original, reversal, right or wrong, points, next round.
7. **Result.** Both scores, winner or tie, rematch, home.
8. **Solo.** The app draws a common word, speaks the reversal, and the human guesses. Store a personal best on device.
9. **How to play.** Four short steps and the `garden` / `nedrag` example.
10. **Settings.** Speech rate, voice when the platform offers more than one, sound effects.

Error copy must name the next tap:

- Word too short, too long, not in the dictionary, already used, or a palindrome: stay on the set-word screen.
- Microphone denied: **Type instead**.
- Speech or TTS unavailable: say so and keep the keyboard path working.

## Stack

Use **Flutter** and the phone's own speech engines.

- `flutter_tts` for AVSpeechSynthesizer on iOS and Android TextToSpeech.
- `speech_to_text` for the microphone.
- A compressed offline English word list shipped as an asset. Look it up in a set. No network call during a match.
- Local storage only for names, settings, and the solo best score.

Keep game rules in one pure Dart module: normalize, validate, reverse, score, and advance the round. Widgets and speech plugins call that module. Unit-test the module without a device voice.

React Native with Expo is allowed only if a later request says the builders are TypeScript-only. Until then, stay on Flutter.

## Privacy and secrecy

- No account and no backend in v1.
- Hold the original word in game state.
- The listen screen must not render the original or the reversal.
- The pass curtain must clear any visible secret before the phone changes hands.
- Paint the original only on the reveal screen.

## Dictionary

- Bundle a public-domain or otherwise redistributable English word list. Record the source and license in the repo.
- Tag words as common, familiar, or rare.
- Default play accepts common and familiar words only.
- Solo draws from the common band.
- Load the list once at startup. Show a loading state. If the asset fails, block match start and say the dictionary could not load.

## Build order

Do these phases in order. A phase is done only when its checks pass.

### Phase 1 — typed MVP

- Flutter app with home, set word, pass curtain, listen, guess, reveal, and result.
- Typed word, reverse, speak, typed guess, right or wrong.
- Two names can be hard-coded. Five rounds. Roles swap. Final score.
- Replay button. No replay cap yet.
- Keyboard path works with no microphone permission.

Done when a person can finish a full match by typing, hear the reversal, and see a correct score.

### Phase 2 — fair words

- Dictionary asset, length rules, letter rules, palindrome rejection, repeat filter.
- Confirm step before a typed word locks.
- Invalid words stay on the set-word screen with the reason.

Done when `kayak`, `ab`, `hello!`, and a made-up string are rejected, and `garden` is accepted.

### Phase 3 — voice

- Mic for the setter and the guesser.
- Transcript confirm before lock or submit.
- Permission denial falls back to typing.
- Slower default speech rate.
- Replay cap of 3.

Done when a denied microphone still allows a full typed match, and a confirmed spoken word starts a round.

### Phase 4 — match feel

- Match setup: names, rounds, timer.
- Scoring table, streak, timer bonus.
- Reveal and rematch.
- Hints remain off unless setup enables them. If enabled, apply the 5-point and 3-point rows.

Done when two named players can set up a match, play it, and rematch with the same names.

### Phase 5 — solo and memory

- Solo mode on the common-word deck.
- Personal best stored on device.
- How to play.
- Settings for speech rate and voice.

Done when solo can be played, the best score survives an app restart, and settings change the spoken rate.

### Phase 6 — polish

- Letter-flip on reveal.
- Haptics on lock and on a correct guess.
- Larger type and screen-reader labels.
- A reduced-motion path that skips the flip.
- A second language only after English plays cleanly.

Done when the reveal animation can be turned off and every main control has a spoken label.

## Agent working rules

- Implement the current phase only. Leave later phases unbuilt.
- Keep the pure rules module covered by unit tests: reverse, normalize, palindrome, scoring, and round advance.
- Use real copy. No placeholder lorem text.
- Handle phone and tablet layouts.
- Do not commit secrets, API keys, or a word list whose license forbids redistribution.
- After each phase, update this file's phase status in a short note at the bottom: done, and what was verified.
- Commit with a message that names the phase.

## Out of scope until asked

- Online multiplayer, leaderboards, and accounts
- A custom backend
- In-app purchases
- User-uploaded dictionaries
- Spelling the reversal letter by letter as the default playback

## Phase status

- Plan uploaded. No app code yet.
