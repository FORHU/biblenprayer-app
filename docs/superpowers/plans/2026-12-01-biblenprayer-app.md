# BibleNPrayer App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the BibleNPrayer V2 prototype as a Flutter iOS/Android app on mock data.

**Architecture:** Feature-first folders; repository interfaces with mock implementations chosen in
`lib/app/services.dart`; `ChangeNotifier` stores read through `ListenableBuilder`; go_router shell;
simulated playback and recording behind interfaces. See
`docs/superpowers/specs/2026-12-01-biblenprayer-app-design.md`.

**Tech Stack:** Flutter 3.50 / Dart 3.14, `material_ui`, go_router 18, lucide_icons_flutter,
flutter_svg (sign-in logos), intl, flutter_test.

The code for each task lives in its commit; this plan lists the files, the tests that drive them and
the commands that verify them. Store logic is written test-first.

---

### Task 1: Theme and shared visuals

**Files:** `lib/app/theme/app_colors.dart`, `lib/app/theme/app_theme.dart`,
`lib/shared/components/landscape.dart`, `photo_card.dart`, `pill.dart`, `panel.dart`,
`progress_bar.dart`, `app_button.dart`, `top_bar.dart`, `wave_mini.dart`, `face_stack.dart`,
`voice_row.dart`, `countdown_ring.dart`, `section_header.dart`, `toast.dart`
**Test:** `test/shared/landscape_test.dart`

- [ ] Write test: `SeededRandom(3)` yields the same sequence as the prototype's `rnd(3)`
      (first value `((3*9301+49297)*9301+49297) % 233280 / 233280`); `buildScene` is deterministic.
- [ ] Run `flutter test test/shared/landscape_test.dart` → FAIL (missing file).
- [ ] Implement tokens, theme, landscape painter and components.
- [ ] Run the test → PASS. Commit `feat: theme tokens and shared components`.

### Task 2: Mock data, models and repositories

**Files:** `lib/shared/people.dart`; `lib/features/bible/models/*.dart`, `api/bible_repository.dart`,
`api/mock_bible_repository.dart`, `api/mock_bible_data.dart`; the same three for `prayers` and `points`.
**Test:** `test/features/mock_repositories_test.dart`

- [ ] Write tests: Genesis 1 has 14 verses; verses 12 and 14 have no takes; verse 2 has 3 takes;
      8 books; 5 requests; balance 1,240; Matthew downloaded.
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: mock repositories with prototype data`.

### Task 3: Stores (test-first)

**Files:** `lib/features/auth/stores/session_store.dart`, `lib/features/bible/stores/bible_store.dart`,
`lib/features/prayers/stores/prayer_store.dart`, `lib/features/points/stores/points_store.dart`,
`lib/app/services.dart`
**Tests:** `test/features/bible_store_test.dart`, `prayer_store_test.dart`, `points_store_test.dart`

- [ ] Write tests: level 3 "Faithful Reader" at start, 14 to next; 14 more takes → level 4;
      first take on an empty verse gets 1 like and raises Genesis/whole-Bible/race counts by 1;
      like toggles ±1 and can change the top take; pray marks once and adds 1 to the count;
      post request goes to the top with 24h and 0 prayed; love gift of 300 to 23 people gives 13 each,
      spends 300 and logs activity; buy 500 adds 500; download costs 10 and fails below 10.
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: stores for bible, prayers, points, session`.

### Task 4: Simulated audio

**Files:** `lib/shared/audio/playback.dart`, `lib/shared/audio/player_store.dart`,
`lib/shared/audio/recorder.dart`, `lib/shared/audio/recorder_controller.dart`
**Tests:** `test/shared/player_store_test.dart`, `test/shared/recorder_controller_test.dart`

- [ ] Write tests (fakeAsync): a 3-item queue reports 1 of 3 → 2 of 3 → done; stop clears it;
      starting a new queue cancels the old one; recorder counts up, auto-stops at max, reports done
      with the length; Record again returns to idle.
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: simulated playback and recording`.

### Task 5: Router, shell and welcome

**Files:** `lib/main.dart`, `lib/app/app.dart`, `lib/app/router/app_router.dart`,
`lib/app/shell/app_shell.dart`, `lib/app/shell/now_playing_bar.dart`,
`lib/features/auth/views/welcome_view.dart`
**Test:** `test/flows/welcome_flow_test.dart` — tap "Create new account" → Home shows "BibleNPrayer".

### Task 6: Home

**Files:** `lib/features/home/views/home_view.dart`, `lib/features/home/components/*.dart`
**Test:** covered by flow tests (verse of the day, journey tiles, level, church race visible).

### Task 7: Bible — books, chapter, verse sheet, recorder panel

**Files:** `lib/features/bible/views/books_view.dart`, `chapter_view.dart`,
`components/book_row.dart`, `verse_row.dart`, `language_chips.dart`, `sheets/verse_sheet.dart`,
`lib/shared/components/recorder_panel.dart`, `sheet_scaffold.dart`, `success_view.dart`
**Test:** `test/flows/bible_flow_test.dart` — open Genesis → tap verse 12 → record → stop → send →
"Your take is in".

### Task 8: Prayers — wall, for me, request/new request/love gift sheets

**Files:** `lib/features/prayers/views/prayers_view.dart`, `components/request_card.dart`,
`components/for_me_section.dart`, `sheets/request_sheet.dart`, `new_request_sheet.dart`,
`love_gift_sheet.dart`
**Test:** `test/flows/prayer_flow_test.dart` — pray for r1 → "Prayer sent" and "You prayed";
ask for prayer → "Request posted"; love gift → "Thank you sent" and balance 940.

### Task 9: Points

**Files:** `lib/features/points/views/points_view.dart`
**Test:** `test/flows/points_flow_test.dart` — buy 500 → 1,740; download Exodus → "Saved", 1,730.

### Task 10: Verify and publish

- [ ] `flutter analyze` → No issues found.
- [ ] `flutter test` → all pass.
- [ ] README (run, structure, swapping mocks for APIs). Commit.
- [ ] Create the GitHub repository and push `main`.
