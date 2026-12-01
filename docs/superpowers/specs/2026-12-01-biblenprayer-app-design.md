# BibleNPrayer app — design

Date: 2026-12-01 · Status: approved

## Goal

A Flutter (iOS + Android) build of the BibleNPrayer V2 prototype: the Bible read aloud one verse per
person, and a prayer wall answered with short voice prayers. All data is mock until the APIs are chosen.
Audio playback and recording are simulated.

Source of truth for screens, copy, colours and example data: the BibleNPrayer V2 HTML prototype.

## Scope

In:

- Welcome (sign-up over a lake scene; every button enters the app).
- Shell with a bottom bar (Home, Bible, Prayers, Points) and a now-playing bar.
- Home: verse of the day, today's journey (3 tiles), level, whole-Bible progress, church race.
- Bible: language chips, edition progress, 8 books → Genesis 1 (14 verses, who read each one).
- Verse sheet: all takes, like a take, the most-liked take is "In the Bible", record your own take.
- Prayers: prayer wall (24-hour countdown ring, faces, Pray) and "For me" (play all, love gift).
- Request sheet (hear the request, record a 20-second prayer), Ask for prayer sheet (title, voice,
  anonymous), Love gift sheet (100/300/500/1000, split evenly), success state for each.
- Points: balance, packs (500/$5, 1000/$10, 2500/$25), download books for 10 points, activity.

Out: real APIs, auth or audio; translated UI copy; dark mode; the prototype's page around the phone;
future ideas (dating, events, pilgrimages, marketplace).

## Architecture

Feature-first, matching `cheapest-go-mobile`:

```
lib/
  app/        app widget, router, shell, theme, services (composition root)
  features/   auth, home, bible, prayers, points
              each: models/ api/ (repository + mock) stores/ views/ components/ sheets/
  shared/     people, audio (playback + recorder), components (landscape, pill, panel, …)
```

- **Repositories** are interfaces (`BibleRepository`, `PrayerRepository`, `PointsRepository`) with
  `Mock…` implementations that add a small latency. `app/services.dart` is the only place that picks
  an implementation, so a real API is one new class and one changed line.
- **Stores** are `ChangeNotifier` singletons created in `app/services.dart` and read with
  `ListenableBuilder`. Each exposes `isLoading` / `error` / `load()`; views show a spinner or a retry.
- **Cross-feature effects:** your takes raise your level, Genesis progress, the whole-Bible count and
  your church's race score. The love gift spends points and marks your request as gifted.
- **Navigation** (go_router): `/welcome`, then a shell route around `/home`, `/bible`,
  `/bible/genesis/1`, `/prayers`, `/points`. Sheets are modal bottom sheets.

## Simulated audio

- `PlaybackEngine` interface → `SimulatedPlaybackEngine` (a timer per item, length from text length).
  `PlayerStore` plays a queue, exposes the current item (label, sub, n of m) and which `key` is playing
  so the verse or voice row highlights.
- `VoiceRecorder` interface → `SimulatedRecorder` (sine-based level). `RecorderController` runs the
  clock, the 48-bar waveform, the progress ring, and auto-stops at the max (verse 30s, prayer 20s,
  request 60s). States: idle → recording → done (Listen, Record again).

## Visuals

Tokens from the prototype CSS: bg `#F5F3F0`, card `#FFFFFF`, soft `#EFEBE7`, ink `#2B2421`,
espresso `#3D312C`, muted `#8C827C`, line `#E6E1DC`, star `#F2B33D`, good `#4E8A5C`, warm `#C9875E`.
DM Sans for UI, Newsreader for scripture (bundled, OFL). Light theme only.
Photos are drawn by `LandscapePainter`, a direct port of the prototype's `scene()` (same palettes,
same seeded random numbers), so each card matches the prototype.

## Mock data (from the prototype)

8 people with churches; Genesis 1:1–14 and Psalm 23:1 (KJV); takes seeded exactly as the prototype
(verses 12 and 14 have none); 8 books with voiced counts; 5 languages; 8,413 of 31,102 verses voiced,
6,940 readers; church race Onnuri 2,318 / Davao Victory 1,204 (you) / Baguio 987; levels Listener 0,
Reader 5, Faithful Reader 10, Voice of the Word 25, Psalmist 50 (you start at 11 verses); 5 prayer
requests; your request "Healing for my 6-year-old daughter" (23 prayed, 3 new); 1,240 points;
Matthew already downloaded; 3 activity rows.

## Testing

- Unit: level thresholds, add take (first take gets 1 like), like toggle, top take, pray, post
  request, love gift split `floor(amount / people)`, buy pack, download refused below 10 points,
  playback queue advance and stop, recorder auto-stop.
- Widget: welcome → home; Genesis → verse sheet → record → send → success; pray for someone;
  ask for prayer; love gift; buy and download in Points.
- `flutter analyze` clean.
