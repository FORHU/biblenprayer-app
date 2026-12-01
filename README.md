# BibleNPrayer

The Bible read aloud by all of us, and prayer you can hear. Every verse is read by a different
person, so the whole Bible becomes one audio Bible in thousands of voices; when someone asks for
prayer, strangers answer with short voice prayers.

This is the Flutter app (iOS and Android) built from the BibleNPrayer V2 prototype. **All data is
mock** while the APIs are being chosen, and **audio is simulated**: playback runs on timers and
recording shows a live waveform without touching the microphone.

## Run it

```sh
flutter pub get
flutter run            # on a connected device or emulator
flutter test           # unit and widget tests
flutter analyze
```

Requires Flutter 3.50+ (Dart 3.14). Material comes from the `material_ui` package.

## What's in it

| Screen | What you can do |
| --- | --- |
| Welcome | Any button signs in with the example account |
| Home | Verse of the day (plays in three voices), today's journey, your level, whole-Bible progress, church race |
| Bible | Switch edition, see progress per book, open Genesis 1 |
| Genesis 1 | See who read each verse, play the chapter, open a verse |
| Verse sheet | Hear and like takes (the most-liked one plays in the Bible), record and send your own |
| Prayers | Prayer wall with a 24-hour countdown, pray with a 20-second recording, ask for prayer |
| For me | Hear everyone who prayed for you, send an optional love gift split among them |
| Points | Buy packs (demo, nothing charged), download books for 10 points, activity |

Only Genesis 1:1–14 (KJV, public domain) has text; other books say so.

## How it's built

```
lib/
  app/          app widget, router (go_router), shell, theme, services.dart
  features/     auth, home, bible, prayers, points
                  models/  api/ (repository interface + mock)  stores/  views/  components/  sheets/
  shared/       people, audio (playback + recorder), components (landscape, pill, panel, …)
```

- **Repositories** (`BibleRepository`, `PrayerRepository`, `PointsRepository`) are interfaces.
  The `Mock…` implementations serve the prototype's example data with a 250 ms delay.
- **Stores** are `ChangeNotifier`s (`BibleStore`, `PrayerStore`, `PointsStore`, `PlayerStore`,
  `SessionStore`). Components read them through `Watch` / `StoreGate`, which show a spinner while
  loading and a retry button on error.
- **Audio** sits behind `PlaybackEngine` and `VoiceRecorder`; `SimulatedPlaybackEngine` and
  `SimulatedRecorder` are the stand-ins.
- **Photos** are drawn: `LandscapePainter` is a port of the prototype's scene generator.

### Moving to the real API

`lib/app/services.dart` is the only place that picks implementations. For each feature:

1. Write `ApiBibleRepository implements BibleRepository` (and so on).
2. Pass it to `Services(...)` instead of the mock.

For real audio, implement `PlaybackEngine` with a player and `VoiceRecorder` with a recorder
(for example the `record` package) and pass those in the same way. Screens and stores don't change.

## Before launch

- Modern translations (NIV, ESV) are copyrighted; each language needs a translation we may use.
- Points sold in the app must go through App Store / Google Play in-app purchase, and never turn
  back into cash.
- Still open: how long a request stays open (the app uses 24 hours), who checks recordings, and
  which existing voice-upload and streaming systems to reuse.

Design and plan: `docs/superpowers/specs/` and `docs/superpowers/plans/`.
Fonts: DM Sans and Newsreader, SIL Open Font License (see `assets/fonts/`).
