# Reverse Way Guess

A same-phone word game. Player 1 says or types a real word. The app reverses the letters, speaks the reversal aloud, and Player 2 guesses the original.

Example: **garden** is spoken as **nedrag**.

The game is built to run completely offline. Speech uses the phone's own engines. The word list ships inside the app. There is no paid API and no cloud speech service.

The detailed build plan is in [PLAN.md](PLAN.md). Build in that phase order. A typed match must work in airplane mode before voice or polish is added.

## Run later

After the Flutter app exists:

```bash
flutter pub get
flutter run
```
