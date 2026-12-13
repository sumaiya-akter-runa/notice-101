# Notice 101

> A calm, scannable notice board for students. Unread notices stand out at a
> glance, tapping one opens it in place and marks it read instantly, and a
> failed save rolls back kindly with a Retry.

![Flutter](https://img.shields.io/badge/Flutter-Dart%203-0891B2)
![Riverpod](https://img.shields.io/badge/state-Riverpod%20codegen-0F2530)
![Analyze](https://img.shields.io/badge/flutter%20analyze-clean-2E7D32)
![Tests](https://img.shields.io/badge/tests-4%20passing-2E7D32)
![i18n](https://img.shields.io/badge/i18n-English%20%7C%20%E0%A6%AC%E0%A6%BE%E0%A6%82%E0%A6%B2%E0%A6%BE-E5484D)

Built for the **10 Minute School Junior Product Engineer (Flutter)** assessment.
Mock data only. No real API keys.

**Contents**
[Demo](#demo) · [Requirements checklist](#requirements-checklist) ·
[Quick start](#quick-start) · [See every state](#see-every-state) ·
[Architecture](#architecture) · [Data flow](#data-flow) ·
[Mock API](#mock-api-contract) · [UX details](#ux-details) ·
[Design decisions](#design-decisions) · [Testing](#testing) ·
[Integration](#integrating-into-an-existing-app) ·
[Not done](#not-done) · [Troubleshooting](#troubleshooting) ·
[AI usage](#ai-usage)

---

## Demo

| Loading | Notices | Expanded |
|---|---|---|
| ![Loading](screenshots/01_loading.png) | ![List](screenshots/02_list.png) | ![Expanded](screenshots/03_expanded.png) |

| Save failed (rollback) | Empty | Error |
|---|---|---|
| ![Rollback](screenshots/04_rollback.png) | ![Empty](screenshots/05_empty.png) | ![Error](screenshots/06_error.png) |

| All caught up | Bangla | Dark mode |
|---|---|---|
| ![Caught up](screenshots/07_caught_up.png) | ![Bangla](screenshots/08_bangla.png) | ![Dark](screenshots/09_dark.png) |

**30-second screen recording:** <DEMO_VIDEO_LINK>

All screenshots were taken on one Android phone.

---

## Requirements checklist

Every line of the brief, and where it lives in the code.

### Must have

| Requirement | Status | Where |
|---|---|---|
| Fetch notices through a repository from a mock API (5 s delay) | Done | `data/mock/mock_notice_adapter.dart`, `data/notice_repository_impl.dart` |
| All / Unread filter chips with an unread count badge | Done | `widgets/filter_bar.dart`, `controllers/notices_state.dart` |
| Pull to refresh | Done | `notices_screen.dart` (`RefreshIndicator`) |
| Optimistic mark-as-read on open, with rollback | Done | `controllers/notices_controller.dart` → `markAsRead` |
| Mark all read, with rollback | Done | `controllers/notices_controller.dart` → `markAllAsRead` |
| Protect against double taps | Done | `pendingIds` set and `_markingAll` flag |
| Tap expands the notice in place, no detail screen | Done | `widgets/notice_card.dart` (`AnimatedSize`) |
| Read state survives an app restart | Done | `data/local/read_state_store.dart` |

### States

| State | Status | Behaviour |
|---|---|---|
| Loading | Done | Pulsing skeleton for the full 5 seconds |
| Empty | Done | "No notices yet" with an icon |
| Error | Done | "Couldn't load notices" with **Retry**. Appears when the phone is offline, or when the debug switch is used |
| Unread filter, nothing left | Done | "You're all caught up" |
| Failed save | Done | Item returns to unread, snackbar with **Retry**, no raw error |

### UI/UX and stack rules

| Requirement | Status | Notes |
|---|---|---|
| Unread obvious without colour alone | Done | Four cues, see [UX details](#ux-details) |
| Tapping opens in place, marks read instantly, badge counts down at once | Done | |
| Latest stable Flutter, Dart 3 | Done | |
| `flutter_riverpod` with `riverpod_annotation` codegen | Done | `@riverpod` controllers and providers |
| `go_router`, `dio`, `freezed` | Done | |
| Folders per feature `data / domain / presentation` | Done | `lib/features/notices/` |
| Screens never import the data layer | Done | Screens depend on `domain` and controllers only |
| English and Bangla with `easy_localization` | Done | No hard-coded user text, typed key constants |
| Colours and spacing from the theme | Done | `ThemeExtension`, `AppSpacing`, `AppRadius` |
| Light and dark mode | Done | Plus a manual System / Light / Dark switch |
| Mock data only, no real API keys | Done | |

### Bonus

| Bonus | Status |
|---|---|
| Category filter chips | Done, combinable with Unread |
| Attachment chip when a notice has a link | Done, opens in the browser |
| Swipe to mark read or unread with undo | **Not done**, see [Not done](#not-done) |

### Deliverables

| Deliverable | Status |
|---|---|
| Git repo with at least 3 meaningful commits | Done, many small commits with conventional prefixes |
| `flutter analyze` clean, code formatted | Done |
| README: how to run, key decisions, what I cut, what I would do next | This file |
| AI usage log, all prompts in a file | [`prompts.md`](prompts.md) |
| Screenshots of every screen on one phone | [`screenshots/`](screenshots) |
| 30-second screen recording | Linked above |

---

## Quick start

Requires the latest stable Flutter (Dart 3) and an Android phone or emulator.

```bash
flutter pub get
dart run build_runner build
flutter run
```

```bash
flutter analyze   # No issues found
flutter test      # 4 tests pass
dart format .
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the app also
runs without the `build_runner` step.

The project was tested on Android only.

---

## See every state

| State | How to trigger |
|---|---|
| Loading | Open the app. The skeleton shows for 5 seconds. |
| Empty | Set `kMockReturnEmpty = true` in `data/mock/mock_config.dart`, then hot restart. |
| Error | **Turn the phone's internet off** and open the app (the mock acts like a real server, so it cannot answer offline). Turn the internet back on and tap **Retry**. Or use the debug menu: **Fail next load**. |
| Rollback | Debug menu → **Fail next save**, then tap an unread notice (or Mark all read). |
| Caught up | Open the Unread filter and read everything. |
| Reset read state | Clear the app's data in Android settings, or reinstall. |

### Debug menu

The brief asks for a small debug switch that makes the next load or save fail
once. It is **hidden by default** so the app looks clean. Show it with:

```bash
flutter run --dart-define=DEBUG_MENU=true
```

A bug icon appears in the app bar. Each option makes the **next** call fail
**once**, then resets itself. It only exists in debug builds.

### Change the delay

The brief mentions both a 5 second delay and "about half a second". I kept the
5 seconds so the loading state is clearly visible. Change one constant to adjust:

```dart
// lib/features/notices/data/mock/mock_config.dart
const Duration kMockDelay = Duration(seconds: 5);
```

---

## Architecture

```
lib/
├─ main.dart                      composition root (wires mock API, prefs, providers)
├─ app.dart                       MaterialApp.router, theme mode, localization
├─ core/
│  ├─ constants/                  app_locales.dart, translation_keys.dart (TKeys)
│  ├─ debug/                      debug_menu.dart
│  ├─ router/                     app_router.dart
│  ├─ theme/                      app_colors, app_spacing, app_motion, app_theme,
│  │                              theme_mode_controller
│  └─ widgets/                    settings_menu.dart (language + theme)
└─ features/notices/
   ├─ domain/                     notice, notice_category, notice_failure,
   │                              notice_repository (+ provider)
   ├─ data/
   │  ├─ dto/                     notice_dto.dart (JSON → domain)
   │  ├─ local/                   read_state_store.dart (shared_preferences)
   │  ├─ mock/                    mock_notice_adapter, mock_config, mock_failures
   │  └─ notice_repository_impl.dart
   └─ presentation/
      ├─ controllers/             notices_controller, notices_state
      ├─ widgets/                 notice_card, filter_bar, skeleton, state_message, ...
      └─ notices_screen.dart

assets/
├─ mock/notices.json              12 notices, English and Bangla
└─ translations/                  en.json, bn.json

test/                             mock_notice_adapter_test, read_state_test
```

### Dependency direction

```
presentation  ───►  domain  ◄───  data
(UI, controller)   (contracts)    (mock API, storage)
```

- **Screens never import the data layer.** The UI only knows the
  `NoticeRepository` interface.
- `main.dart` is the **composition root**. It builds the Dio client with the mock
  adapter and overrides `noticeRepositoryProvider`. It is the only place that
  knows both sides.
- Replacing the mock with a real API means replacing one `HttpClientAdapter`.
  No UI change.

### Tech choices

| Need | Choice | Why |
|---|---|---|
| State | `flutter_riverpod` + `riverpod_annotation` | Brief, compile-safe, easy to override in tests |
| Routing | `go_router` | Brief, routes in one place |
| Networking | `dio` + custom mock adapter | Errors are real `DioException`s |
| Models | `freezed` | Immutable models and `copyWith` for rollback |
| Storage | `shared_preferences` | Small set of read ids and the theme choice |
| i18n | `easy_localization` | JSON per language, runtime switch |
| Links | `url_launcher` | Attachment chip |

---

## Data flow

### Loading

```
NoticesScreen ─ watches ─► NoticesController (AsyncNotifier)
                                   │ build()
                                   ▼
                          NoticeRepository (interface)
                                   │
                                   ▼
                          NoticeRepositoryImpl ──► Dio ──► MockNoticeAdapter (5 s)
                                   │
                                   └──► ReadStateStore (read ids saved on device)
```

A notice counts as **read** if the server says so **or** the local store
remembers it. That merge makes read state survive a restart, because the mock
server keeps its flags only in memory.

### Optimistic update with rollback

```
tap ─► flip to read now ─► add id to pendingIds ─► save in background
                                                      │
                       success ◄──────────────────────┤
                       clear pending                  │
                                                      ▼
                       failure ─► restore previous value ─► snackbar + Retry
```

- `pendingIds` is a `Set`, so a second tap on the same notice is ignored while its
  save is running.
- **Mark all read** keeps a **snapshot of the whole list** and restores it if the
  save fails. A flag blocks a second tap while the request runs.
- The repository turns Dio errors into a `NoticeFailure`. The UI never sees a raw
  error, only "Couldn't mark as read" and Retry.

### Refresh behaviour

A failed pull-to-refresh keeps the **old list** on screen. The error screen only
shows when there is no data to show.

### Offline behaviour

The mock adapter checks that the phone can reach the internet
(`requireInternet: true` in `main.dart`). With no connection it throws a Dio
`connectionError`, exactly what a real network drop produces, so the error
state and Retry behave like they would against a real server. Tests use the
default `requireInternet: false`.

---

## Mock API contract

Served in-process by `MockNoticeAdapter`, which plugs into Dio like a real server.

| Call | Returns | Notes |
|---|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` | All notices |
| `GET /notices?filter=unread` | `200`, same shape | Only `is_read: false` |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` | Marks one read |
| `POST /notices/read-all` | `200 { updated: <count> }` | Marks all read |

- Read flags are kept in memory, so the next `GET` returns the new state.
- No random errors. Failures only happen offline or when the debug switch is on.
- A failure is thrown as a Dio `connectionError`.
- The `filter=unread` endpoint and `fetchNotices(unreadOnly: true)` exist and are
  tested. The screen itself filters the list it already holds, so switching the
  chip is instant and a notice opened in the Unread filter can stay open
  (see [UX details](#ux-details)).

### Mock data

`assets/mock/notices.json` has **12 notices** in English and Bangla across three
categories: 6 unread, 6 read, 2 with a link.

- The brief gives 5 starter notices. I wrote 12 of my own in the same style (the
  brief asks for 12), reusing the same wording for several of the starter ones.
  The ids and order differ from the brief's sample.
- The brief's `published_at` is only a time of day, but the design shows
  "2 h ago" and "Yesterday". So each notice stores `hours_ago`, and the mock API
  turns that into a real timestamp at startup. Relative times stay correct on
  any day.

---

## UX details

### Unread is obvious without colour alone

| Cue | Why it works without colour |
|---|---|
| Bold title | Weight, not hue |
| Text badge "New" | Readable in greyscale |
| Left accent bar | Shape and position |
| Tinted background | Extra, redundant cue |

Read cards fade. Screen readers announce "New" before the title.

### Opening a notice in the Unread filter

A notice opened inside the Unread filter is marked read straight away and the
badge counts down, but the card **stays open** so the student can read the full
text. It leaves the list when it is collapsed.

### Motion

Calm and short, per the brief's mood. All durations (150 to 300 ms) live in
`AppMotion`. When the device has **reduce motion** turned on, animations switch off.

| Where | Animation |
|---|---|
| Card expand | Smooth open, arrow rotates |
| Unread → read | Background fades, title weight eases, "New" fades out |
| Unread count | Number scales when it changes |
| Loading | Soft pulsing skeleton |
| Empty / caught up / error | Icon fades and scales in |

### Time labels

"5 min ago", "2 h ago", "Yesterday", then the weekday. Localised in Bangla.

### Settings menu

One menu (the sliders icon) holds **Language** (English, বাংলা) and **Theme**
(System, Light, Dark). The theme choice is remembered across restarts, so the
app bar stays uncluttered.

### Layout safety

Empty, caught-up and error views scale down instead of overflowing on small
screens or large system fonts. Filter chips wrap onto a second line.

---

## Design decisions

- **Dio mock adapter instead of a fake class.** Everything above the adapter
  behaves as if it talks to a real server, and error handling is exercised against
  real `DioException`s.
- **Domain failures.** The repository converts Dio errors into `NoticeFailure`,
  so the UI never depends on Dio.
- **Interface in domain, wiring in `main.dart`.** The repository is exposed as a
  Riverpod provider that `main.dart` overrides. Tests and a future real API swap
  it without touching the UI.
- **`freezed` for `Notice` and the screen state.** `copyWith` makes the rollback
  a one-line restore.
- **Palette.** I used the brief's suggested palette (`#0891B2`, `#E6F6FA`,
  `#0F2530`, `#E5484D`). All colours live in one `ThemeExtension`, so a brand
  palette can be swapped by editing one file. The dark palette is my own; the
  small accent text uses a darker teal to keep contrast on a white background.
- **Material icons instead of the wireframe's emoji.** They scale and theme
  consistently.
- **Riverpod retry disabled.** Riverpod 3 retries failed providers
  automatically, which would delay the error state. I turned it off on the
  controller so Retry is immediate and predictable.
- **Server or local.** Read state is the union of the server flag and the local
  store, which survives a restart.
- **Filter on the client.** The list is filtered from state already in memory,
  which keeps chip changes instant and lets an opened notice stay visible.
- **No hard-coded user text.** Every string goes through typed key constants
  (`TKeys`), namespaced under `notices.`.
- **Tests where logic lives.** The mock API and the read store are tested. The
  UI was verified on a device.

---

## Testing

```bash
flutter test
```

| Test | What it proves |
|---|---|
| Mock adapter: list | `GET /notices` returns 12 notices |
| Mock adapter: read | Marking one read changes the next unread `GET` |
| Mock adapter: failure | The debug switch fails once, then recovers |
| Read store | Read ids survive a new store instance (a simulated restart) |

Checked by hand on a phone: loading, empty, error (offline and debug switch),
Retry, rollback, Mark all read, double tap, filters, category chips, attachment
link, language and theme switch, restart persistence.

---

## Integrating into an existing app

This feature is built to be dropped into a larger app.

1. Expose `NoticesScreen` or its route from your router.
2. Override `noticeRepositoryProvider` with a repository backed by your real API.
   Implement the three methods of `NoticeRepository`.
3. Replace the values in `AppColors` and `AppTheme` with your design tokens.
4. Merge the `notices.*` keys into your translation files. They are namespaced,
   so they will not clash.
5. Remove or keep `DebugMenu`. It is hidden unless `--dart-define=DEBUG_MENU=true`
   is set.

---

## Not done

Said plainly, so nothing here surprises a reviewer:

- **Swipe to mark read or unread with undo** (bonus). I preferred to finish the
  core well.
- **Widget and golden tests.** Only the mock API and read store have tests.
- **Android package id** is still the Flutter default (`com.example.notice_101`).
- **Debug menu imports the data layer** (`MockFailures`). It lives in `core/`
  because it is debug tooling, not a screen, but it is a deliberate exception.
- **The prompt log is a summary.** `prompts.md` lists each request in order, in
  my own words, not a raw transcript.
- Tested on Android only.

## With more time

- Swipe actions with undo, using the same optimistic and rollback path
- Widget tests for rollback, filters and double taps with a fake repository
- A pagination-ready API contract
- A full screen reader pass on a device
- Replace the dart-define debug flag with a proper build flavor
- Set a real package id and app icon

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `*.g.dart` or `*.freezed.dart` not found | `dart run build_runner build` |
| `No supported devices` | Connect an Android phone or emulator, check `flutter devices` |
| Error screen on every launch | The phone is offline, which is the intended behaviour. Reconnect and tap Retry. |
| Every notice shows as read | Read state is saved on the device. Clear app data or reinstall. |
| Debug bug icon is missing | Run with `--dart-define=DEBUG_MENU=true` |
| Link chip does nothing | Needs a browser. Android 11+ is handled by the `queries` entry in the manifest. |
| Manifest change has no effect | Do a full rebuild: `flutter clean`, then `flutter run` |

---

## AI usage

I used Claude for planning, code and debugging. Every request is listed in order
in [`prompts.md`](prompts.md).

I ran each step on a device, and fixed the errors it produced along the way
(file name mismatches, a misplaced `pubspec` section, a misplaced file, a
temporary debug line left in `main.dart`). I can explain every file and
decision in this repository.

---

## Author

**Sumaiya Akter Runa**, Junior Flutter Developer, Chattogram, Bangladesh

[GitHub](https://github.com/sumaiya-akter-runa) ·
[LinkedIn](<LINKEDIN_LINK>) · runaakter3301@gmail.com