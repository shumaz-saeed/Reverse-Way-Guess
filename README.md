# Reverse Way Guess

A same-phone word game. Player 1 says or types a real word. The app reverses the letters, speaks the reversal aloud, and Player 2 guesses the original.

Example: **garden** is spoken as **nedrag**.

The game runs completely offline. Speech uses the phone's own engines. The word list ships inside the app. There is no paid API and no cloud speech service.

## Run

```bash
flutter pub get
flutter test
flutter run
```

On this Linux machine you can also run:

```bash
flutter run -d linux
flutter run -d chrome
```

The detailed build plan is in [PLAN.md](PLAN.md).
