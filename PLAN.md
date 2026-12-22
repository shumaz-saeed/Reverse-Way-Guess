# Reverse Way Guess — detailed build plan

This plan is the build contract. Follow it in order. The finished game must run with the phone in airplane mode. It must not call a paid API, a free cloud API, or any network service during play.

## 1. Product

**Reverse Way Guess** is a same-phone word game.

1. Player 1 says or types one real English word and confirms it.
2. The app reverses every letter. `garden` becomes `nedrag`. `table` becomes `elbat`. `cat` becomes `tac`.
3. The phone speaks the reversed spelling aloud. Player 2 does not see the original word or the reversed spelling.
4. Player 2 guesses the original word by speaking or typing.
5. The app reveals both forms, awards points, and the two players swap roles.

The secret word stays on the device. There is no account, no server, and no match history uploaded anywhere.

## 2. Offline rule

A full match must work in airplane mode after the app is installed.

Allowed:

- The phone's built-in text-to-speech engine, using a voice already installed on the device.
- The phone's built-in speech recognizer, and only when that recognizer can run on the device.
- A word list shipped inside the app.
- Local storage for names, settings, and the solo best score.
- The keyboard, which is always available.

Not allowed:

- Paid speech, voice, dictionary, or translation APIs.
- Free cloud APIs, including Google Cloud, Apple cloud speech, Azure, OpenAI, ElevenLabs, Amazon Polly, or any hosted word lookup.
- API keys, tokens, or `.env` secrets.
- Downloading a voice, a model, or a dictionary while a match is starting.
- Analytics, ads, crash reporters, or remote config that need the network.
- A login, a backend, or online multiplayer.

If on-device speech recognition is missing, the microphone button explains that and the player types. The app must not silently send audio to the internet.

If the installed text-to-speech voice cannot speak, the listen screen says speech is unavailable and offers to show the reversed spelling as a fallback for that round only. The typed match still finishes.

Airplane-mode acceptance: install the app, turn on airplane mode, finish a typed match, hear the reversal, and see the score. No network prompt may appear.

## 3. Locked game rules

- One word. 3 to 12 letters. English letters `a` to `z` only.
- Reject spaces, hyphens, apostrophes, numbers, and emoji.
- Lowercase the word before reverse, dictionary lookup, and guess comparison.
- The setter's word must be in the bundled dictionary.
- Reject palindromes such as `kayak`, `level`, and `noon`. The reversal is the same word.
- Reject a word already used in the current match.
- Speech input always shows the transcript. The player taps **Lock word** or **Submit guess** before it counts.
- One official guess per round.
- The listener may replay the spoken reversal. After voice is added, cap replays at 3.
- Default speech rate is slightly slower than the phone default, so clusters like `nedrag` stay clear.
- Playback pronounces the reversed spelling as a word. It does not spell letter by letter unless the player turns on that hint.
- The guess is correct only when the normalized guess equals the original word.

## 4. Scoring

Only the guesser scores. Roles swap every round, so each player sets and guesses the same number of times.

| Result | Points |
| --- | --- |
| Correct, no hint | 10 |
| Correct after the reversed spelling is shown | 5 |
| Correct after the first letter is also shown | 3 |
| Miss, timeout, or skip | 0 |
| Each clean solve after the first in a streak | +2 |

Timer, when enabled: 20, 30, or 45 seconds. A clean solve in the first half of the clock adds +2. A timeout scores 0 and reveals the word.

Default match: 5 rounds per player, 10 rounds total. Higher score wins. Equal scores are a tie.

Hints stay off unless match setup turns them on. The first playable build has no hints.

## 5. Round flow

1. Show whose turn it is to set the word.
2. Setter speaks or types. The app shows the text. Setter taps **Lock word**.
3. If the word is invalid, stay on this screen and say why.
4. Show the pass curtain. Clear the secret from the screen. The next player taps **I'm the other player**.
5. Speak the reversal once, automatically. Show replay, and replays left once the cap exists.
6. Listener guesses by voice or keyboard and confirms.
7. Reveal original, reversal, correct or wrong, and points earned.
8. Swap roles. After the last round, show the result and offer a rematch with the same names.

Solo mode skips the curtain. The app draws a common word, speaks its reversal, and the human guesses.

## 6. Screens

Each screen that can fail needs an empty, loading, or error state with the next tap named in the message.

1. **Home.** Title, short line of rules, Pass and Play, Solo, How to Play, Settings.
2. **Match setup.** Two names, rounds per player, timer off or 20/30/45, hints off by default. Start is disabled until both names are filled.
3. **Set word.** Text field, microphone, transcript, **Lock word**, validation message.
4. **Pass curtain.** No word on screen. One button: **I'm the other player**.
5. **Listen and guess.** Replay, guess field, microphone, **Submit guess**. Hint buttons only when hints are on. The original and the reversal are not drawn.
6. **Reveal.** Original, reversal, result, points, **Next round**.
7. **Result.** Both scores, winner or tie, **Rematch**, **Home**.
8. **Solo.** Same listen-and-guess loop, then the solo score and personal best.
9. **How to play.** Four steps and the `garden` / `nedrag` example.
10. **Settings.** Speech rate, installed voice, sound effects, reduced motion. No account row.

Messages:

- Too short, too long, bad characters, not in the dictionary, already used, or a palindrome: stay on Set word.
- Microphone permission denied: **Type instead**.
- On-device recognition unavailable: **Type instead**. Do not offer a cloud fallback.
- Dictionary failed to load: block **Start** and say the word list could not load.
- Text-to-speech unavailable: say so on the listen screen and keep the round playable.

## 7. Stack

Use Flutter. Speech stays on the phone.

| Need | Choice | Why |
| --- | --- | --- |
| App | Flutter, Dart | One codebase for Android and iOS |
| Speak the reversal | `flutter_tts` | Wraps Android TextToSpeech and iOS AVSpeechSynthesizer. No API key. |
| Hear a word | `speech_to_text` with on-device recognition required | Uses the platform recognizer. If on-device mode is unavailable, typing remains. |
| Word check | Bundled asset, loaded into a set | No network lookup |
| Saved settings | `shared_preferences` or equivalent local store | Stays on the device |
| Rules | Pure Dart module | Testable without a microphone |

Do not add Firebase, a HTTP client for gameplay, or any package that requires a key.

React Native is not the plan unless a later request changes the stack.

## 8. Code layout

```text
lib/
  main.dart
  app.dart
  game/
    normalize.dart
    reverse.dart
    validate.dart
    score.dart
    match.dart
  data/
    dictionary.dart
    settings_store.dart
  speech/
    speaker.dart
    listener.dart
  screens/
    home_screen.dart
    setup_screen.dart
    set_word_screen.dart
    curtain_screen.dart
    listen_screen.dart
    reveal_screen.dart
    result_screen.dart
    solo_screen.dart
    how_to_play_screen.dart
    settings_screen.dart
assets/
  dictionary/words.txt
  dictionary/LICENSE.txt
test/
  game_rules_test.dart
```

`game/` must not import Flutter widgets or speech plugins. Screens call `game/` and `speech/`.

## 9. Dictionary

- Ship one English word list in `assets/dictionary/words.txt`, one lowercase word per line.
- Use a list whose license allows redistribution inside the app. Put the source and license text in `assets/dictionary/LICENSE.txt`.
- A practical source is the public-domain ENABLE or SCOWL word lists, filtered to 3–12 letters.
- Mark a smaller common subset for solo draws and for the default accept list. Until frequency tags exist, the bundled list itself is the accept list, and solo draws from words of 4 to 8 letters.
- Load the file once at startup. Keep it in memory for the session.
- Lookup is exact after normalization. Do not stem, and do not accept a word that is only a close spelling.

## 10. Speech behavior

Speaking:

- Initialize the platform TTS engine at startup.
- Pick an English voice that is already installed.
- Speak at about 0.45 on the plugin's 0.0–1.0 rate scale, adjustable in Settings.
- Stop any current utterance before a replay.
- Do not request a network voice.

Listening:

- Ask for microphone permission only when the player taps the mic.
- Require on-device recognition.
- Take the first result, strip it to letters, and show it for confirmation.
- If the result has spaces, keep the first token only when that token is the whole utterance after trimming. Otherwise ask the player to say one word.
- Never upload the recording.

## 11. Secrecy

- Keep the original word in match state, not in a visible text widget, until Reveal.
- The curtain clears the set-word field before the phone changes hands.
- The listen screen shows neither the original nor the reversal.
- Screenshots are not blocked in v1. The curtain and the hidden listen screen are the protection.
- Do not write the secret word to logs.

## 12. Build phases

Build one phase at a time. A phase is done only when its checks pass. Do not start polish before a typed offline match works.

### Phase 1 — typed offline match

- Create the Flutter app.
- Home, set word, curtain, listen, guess, reveal, result.
- Type a word, reverse it, speak it with platform TTS, type a guess, score the round.
- Hard-coded names are acceptable. Five rounds. Roles swap. Final score.
- Replay button. No replay cap yet.
- No microphone required.
- No network permission in the Android manifest beyond what Flutter adds by default. Remove the internet permission if the template added it and nothing offline needs it.

Done when, in airplane mode, two people can finish a typed match, hear `nedrag` after `garden`, and see the score.

### Phase 2 — fair words

- Bundle the dictionary and license.
- Enforce length, letters, dictionary membership, palindromes, and repeats.
- Confirm the typed word before it locks.
- Invalid words stay on Set word with the reason.

Done when `kayak`, `ab`, `hello!`, and `zzzxq` are rejected, and `garden` is accepted, with the phone offline.

### Phase 3 — on-device voice

- Microphone for setter and guesser.
- Transcript confirmation before lock or submit.
- Permission denial and missing on-device recognition both fall back to typing.
- Slower default speech rate.
- Replay cap of 3.
- No cloud recognition path.

Done when a denied microphone still allows a full typed match, and a confirmed on-device transcript can start a round. If the test device has no on-device recognizer, the fallback message is the passing result for the mic path.

### Phase 4 — match setup and scoring

- Names, rounds per player, timer, hints off by default.
- Full scoring table, streak, timer bonus, timeout.
- Rematch with the same names.
- If hints are enabled, showing the reversal scores 5 and showing the first letter scores 3.

Done when two named players can set up a match, finish it, and rematch, offline.

### Phase 5 — solo and saved settings

- Solo mode using the bundled list.
- Personal best saved on the device and still there after restart.
- How to play.
- Settings for speech rate and installed voice.

Done when solo works offline, the best score survives a restart, and changing the rate changes the next utterance.

### Phase 6 — polish

- Letter-flip on reveal, skipped when reduced motion is on.
- Haptics on lock and on a correct guess.
- Larger type and screen-reader labels on the main controls.
- Phone and tablet layouts.

Done when the flip can be turned off and the main buttons have spoken labels.

## 13. Tests

Unit tests, no device required:

- `reverse("garden") == "nedrag"`
- `reverse("Table")` compares equal to `elbat` after normalize
- palindrome detection for `kayak` and `level`
- rejection of `ab`, `hello!`, and a 13-letter string
- guess match ignores case
- scoring rows, streak bonus, and timer bonus
- role swap and match end after the configured rounds

Manual checks on a phone or emulator:

- Airplane mode, typed match, audible reversal
- Curtain hides the word
- Listen screen does not show the answer
- Mic denial still allows typing

## 14. Working rules

- Implement the current phase only.
- Use real copy. No lorem ipsum.
- Do not commit API keys, because the app must not need any.
- Do not add a paid or cloud dependency to make speech easier.
- After each phase, add a line under Phase status: what shipped and what was checked.
- Commit as `shumaz-saeed`.
- Push the phase to `https://github.com/shumaz-saeed/Reverse-Way-Guess`.

## 15. Out of scope until asked

- Online multiplayer, leaderboards, accounts
- Any backend
- In-app purchases or ads
- User-uploaded dictionaries
- Extra languages
- Letter-by-letter spelling as the default playback

## 16. Phase status

- Detailed offline plan written.
- Playable offline Flutter build added: typed match, dictionary checks, on-device voice with typing fallback, scoring, solo, and settings.
