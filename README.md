# Notice 101

> A calm, scannable notice board for students. Unread notices stand out at a
> glance, tapping one opens it in place and marks it read instantly, and a
> failed save rolls back kindly with a Retry.

![Flutter](https://img.shields.io/badge/Flutter-Dart%203-0891B2)
![Riverpod](https://img.shields.io/badge/state-Riverpod%20codegen-0F2530)
![Analyze](https://img.shields.io/badge/flutter%20analyze-clean-2E7D32)
![Tests](https://img.shields.io/badge/tests-4%20passing-2E7D32)
![i18n](https://img.shields.io/badge/i18n-English%20%7C%20%E0%A6%AC%E0%A6%BE%E0%A6%82%E0%A6%B2%E0%A6%BE-E5484D)

A Flutter coding assessment project. Mock data only. No real API keys.

**Contents**
[Demo](#demo) · [Reviewer quick guide](#reviewer-quick-guide) ·
[Requirements checklist](#requirements-checklist) · [Quick start](#quick-start) ·
[Architecture](#architecture) · [Data flow](#data-flow) ·
[Mock API](#mock-api-contract) · [UX details](#ux-details) ·
[Design decisions](#design-decisions) · [Testing](#testing) ·
[Integration](#integrating-into-an-existing-app) · [What I cut](#what-i-cut) ·
[Troubleshooting](#troubleshooting) · [AI usage](#ai-usage)

---

## Demo

**30-second screen recording:** [Watch on Google Drive](https://drive.google.com/drive/folders/1lOf1EBehOha4xDyNNwGsofGrn2SSreBI?usp=sharing)

All screenshots were taken on one Android phone.

### Core flow

<table width="100%">
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/01_loading.png" width="250" alt="Loading"><br>
      <b>1. Loading</b><br>
      <sub>Skeleton placeholders while the mock API answers (5 s).</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/02_list.png" width="250" alt="Notices"><br>
      <b>2. Notices</b><br>
      <sub>Unread: bold title, "New" badge, accent bar. Read ones fade back.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/03_expanded.png" width="250" alt="Opened in place"><br>
      <b>3. Opened in place</b><br>
      <sub>The card expands, is marked read at once, and the count drops. Notices with a link show an attachment chip.</sub>
    </td>
  </tr>
</table>

### States

<table width="100%">
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/04_rollback.png" width="250" alt="Save failed"><br>
      <b>4. Save failed (rollback)</b><br>
      <sub>The notice returns to unread and a snackbar offers <b>Retry</b>. No raw error.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/05_empty.png" width="250" alt="Empty"><br>
      <b>5. Empty</b><br>
      <sub>"No notices yet" when the server returns nothing.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/06_error.png" width="250" alt="Error"><br>
      <b>6. Error</b><br>
      <sub>Offline or a failed load, with a Retry action.</sub>
    </td>
  </tr>
</table>

### Filters, language and theme

<table width="100%">
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/07_caught_up.png" width="250" alt="All caught up"><br>
      <b>7. All caught up</b><br>
      <sub>The Unread filter shows a friendly view once everything is read.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/08_bangla.png" width="250" alt="Bangla"><br>
      <b>8. Bangla</b><br>
      <sub>Full Bangla localisation, including times and categories.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/09_dark.png" width="250" alt="Dark mode"><br>
      <b>9. Dark mode</b><br>
      <sub>Dark palette with the same layout and cues.</sub>
    </td>
  </tr>
</table>

### Settings and more

<table width="100%">
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/10_settings_menu.png" width="250" alt="Settings menu"><br>
      <b>10. Settings menu</b><br>
      <sub>Language (English, বাংলা) and theme (System, Light, Dark) in one menu.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/11_category_filter.png" width="250" alt="Category filter"><br>
      <b>11. Category filter</b><br>
      <sub>Unread and a category chip combine, so only unread exam notices are shown.</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/12_unread_restored.png" width="250" alt="Unread restored"><br>
      <b>12. Unread restored</b><br>
      <sub>After the rollback the notice is unread again and the Unread count is back to its previous value.</sub>
    </td>
  </tr>
</table>

---

## Reviewer quick guide

See every state in about a minute.

```bash
flutter pub get
flutter run
```

| To see | Do this |
|---|---|
| Loading | Open the app. The skeleton shows for 5 seconds. |
| Error + Retry | Turn the phone's internet off, open the app, then turn it on and tap **Retry**. Or use the bug icon → **Fail next load**. |
| Rollback + Retry | Bug icon → **Fail next save**, then tap an unread notice. It flips to read, then returns to unread with a snackbar and **Retry**. |
| Empty | Set `kMockReturnEmpty = true` in `lib/features/notices/data/mock/mock_config.dart`, then hot restart. |
| All caught up | Open the **Unread** chip and read everything. |
| Fresh data | Read state is saved on the device. Clear the app's data to get the unread notices back. |

The bug icon is shown in debug builds (`flutter run`) and hidden in release
builds. Each option makes the **next** load or save fail **once**, then resets.
Hide it for clean screenshots with `--dart-define=DEBUG_MENU=false`.

---

## Requirements checklist

### Must have

| Requirement | Where |
|---|---|
| Fetch notices through a repository from a mock API (5 s delay) | `data/mock/mock_notice_adapter.dart`, `data/notice_repository_impl.dart` |
| All / Unread filter chips with an unread count badge | `widgets/filter_bar.dart`, `controllers/notices_state.dart` |
| Pull to refresh | `notices_screen.dart` (`RefreshIndicator`) |
| Optimistic mark-as-read on open, with rollback | `controllers/notices_controller.dart` → `markAsRead` |
| Mark all read, with rollback | `controllers/notices_controller.dart` → `markAllAsRead` |
| Protection against double taps | `pendingIds` set and `_markingAll` flag |
| Tap expands the notice in place, no detail screen | `widgets/notice_card.dart` (`AnimatedSize`) |
| Read state survives an app restart | `data/local/read_state_store.dart` |

### States

| State | Behaviour |
|---|---|
| Loading | Pulsing skeleton for the full 5 seconds |
| Empty | "No notices yet" with an icon |
| Error | "Couldn't load notices" with **Retry**, shown when the phone is offline or the debug switch is used |
| Unread filter, nothing left | "You're all caught up" |
| Failed save | Item returns to unread, snackbar with **Retry**, no raw error |

### UI/UX and stack

| Requirement | Notes |
|---|---|
| Unread obvious without colour alone | Four cues, see [UX details](#ux-details) |
| Opening marks read instantly, the badge counts down at once | |
| Latest stable Flutter, Dart 3 | |
| `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed` | |
| Folders per feature `data / domain / presentation` | `lib/features/notices/` |
| Screens never import the data layer | No file under `presentation/` imports `data/`. Screens use controllers and the `domain` interface |
| English and Bangla with `easy_localization`, no hard-coded user text | Typed key constants (`TKeys`) |
| Colours and spacing from the theme | `ThemeExtension`, `AppSpacing`, `AppRadius` |
| Light and dark mode | Plus a manual System / Light / Dark switch |
| Mock data only | |

### Bonus

| Bonus | Status |
|---|---|
| Category filter chips | Done, combinable with Unread |
| Attachment chip when a notice has a link | Done, opens in the browser |
| Swipe to mark read or unread with undo | Cut, see [What I cut](#what-i-cut) |

### Deliverables

| Deliverable | Where |
|---|---|
| Git repo with meaningful commits | This repository |
| `flutter analyze` clean, code formatted | Run the commands below |
| README | This file |
| AI usage log | [`prompts.md`](prompts.md) |
| Screenshots of every screen on one phone | [`assets/screenshots/`](assets/screenshots) |
| 30-second screen recording | Linked in [Demo](#demo) |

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
runs without the `build_runner` step. The project was tested on Android.

### Change the delay

The States section of the brief asks for a 5 second delay, while the Mock API
section mentions about half a second. I kept 5 seconds so the loading state is
clearly visible. One constant changes it:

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
  adapter and overrides `noticeRepositoryProvider`.
- Replacing the mock with a real API means replacing one `HttpClientAdapter`.
  No UI change.

### Tech choices

| Need | Choice | Why |
|---|---|---|
| State | `flutter_riverpod` + `riverpod_annotation` | Compile-safe, easy to override in tests |
| Routing | `go_router` | Routes in one place |
| Networking | `dio` + custom mock adapter | Errors are real `DioException`s |
| Models | `freezed` | Immutable models, `copyWith` for rollback |
| Storage | `shared_preferences` | Read ids and the theme choice |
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
`connectionError`, which is what a real network drop produces, so the error
state and Retry behave as they would against a real server. Tests use the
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
- No random errors. Failures happen only offline or with the debug switch.
- The `filter=unread` call is implemented and covered by a test. The screen
  filters the list it already holds, so chip changes are instant and an
  opened notice can stay visible (see [UX details](#ux-details)).

### Mock data

`assets/mock/notices.json` has **12 notices** in English and Bangla across three
categories: 6 unread, 6 read, 2 with a link.

- The five starter notices from the brief are included with the same titles and
  read flags, and seven more were added. Their ids differ from the starter ids.
- The starter `published_at` is only a time of day, but the design shows
  "2 h ago" and "Yesterday". So each notice stores `hours_ago`, and the mock API
  turns that into a real timestamp at startup. Relative times stay correct on
  any day.
- The two attachment links point to public pages as stand-ins, since the data is
  fictional.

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
badge counts down, but the card **stays open** so the full text can be read. It
leaves the list when it is collapsed.

### Motion

Calm and short. All durations (150 to 300 ms) live in `AppMotion`, and animations
switch off when the device has **reduce motion** turned on.

| Where | Animation |
|---|---|
| Card expand | Smooth open, arrow rotates |
| Unread → read | Background fades, title weight eases, "New" fades out |
| Unread count | Number scales when it changes |
| Loading | Soft pulsing skeleton |
| Empty / caught up / error | Icon fades and scales in |

### Other details

- **Time labels:** "5 min ago", "2 h ago", "Yesterday", then the weekday, localised.
- **Settings menu:** one menu (the sliders icon) holds Language (English, বাংলা)
  and Theme (System, Light, Dark). The theme choice is remembered.
- **Filter chips:** they always start at the left edge, in every language, and
  wrap to a second line on narrow screens.
- **Layout safety:** empty, caught-up and error views scale down instead of
  overflowing on small screens or large fonts.

---

## Design decisions

- **Dio mock adapter instead of a fake class.** Everything above the adapter
  behaves as if it talks to a real server, and error handling runs against real
  `DioException`s.
- **Domain failures.** The repository converts Dio errors into `NoticeFailure`,
  so the UI never depends on Dio.
- **Interface in domain, wiring in `main.dart`.** The repository is a Riverpod
  provider that `main.dart` overrides, so tests and a future real API swap it
  without touching the UI.
- **`freezed` for `Notice` and the screen state.** `copyWith` makes the rollback
  a one-line restore.
- **Palette.** The brief's suggested palette (`#0891B2`, `#E6F6FA`, `#0F2530`,
  `#E5484D`). All colours live in one `ThemeExtension`, so a brand palette can be
  swapped by editing one file. The dark palette is my own, and the small accent
  text uses a darker teal to keep contrast on white.
- **Material icons instead of emoji.** They scale and theme consistently.
- **Riverpod retry disabled.** Riverpod 3 retries failed providers
  automatically, which would delay the error state, so Retry is explicit.
- **Client-side filtering.** The list is filtered from state already in memory.
- **No hard-coded user text.** Every string goes through typed key constants,
  namespaced under `notices.`.
- **Debug tooling in `core/debug`.** The failure switch is development tooling,
  kept outside the screens and shown only in debug builds.
- **Tests where logic lives.** The mock API and the read store are tested. The UI
  was checked on a device.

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

---

## Integrating into an existing app

1. Expose `NoticesScreen` or its route from your router.
2. Override `noticeRepositoryProvider` with a repository backed by your real API
   (three methods of `NoticeRepository`).
3. Replace the values in `AppColors` and `AppTheme` with your design tokens.
4. Merge the `notices.*` translation keys. They are namespaced to avoid clashes.
5. Remove `DebugMenu`. It is already hidden in release builds.

---

## What I cut

- **Swipe to mark read or unread with undo:** This was an optional bonus feature. I prioritized completing and testing the core requirements first, especially optimistic updates, rollback handling, and the required loading, empty, and error states.

### With more time

- Add swipe actions with undo using the same optimistic update and rollback logic.
- Add widget tests for rollback, filters, and double-tap protection with a fake repository.
- Introduce a pagination-ready API contract for handling larger notice lists.
- Perform a screen reader accessibility review on a physical device.
- Add a proper build flavor for development-only debug tools.
---

## Troubleshooting

| Problem | Fix |
|---|---|
| `*.g.dart` or `*.freezed.dart` not found | `dart run build_runner build` |
| `No supported devices` | Connect an Android phone or emulator, check `flutter devices` |
| Error screen on every launch | The phone is offline, which is intended. Reconnect and tap Retry. |
| Every notice shows as read | Read state is saved on the device. Clear app data or reinstall. |
| Bug icon is missing | It only shows in debug builds. Use `flutter run`, and do not pass `--dart-define=DEBUG_MENU=false` |
| Manifest change has no effect | `flutter clean`, then `flutter run` |

---

## AI usage

I used Claude for planning, code and debugging. Every request is listed in order
in [`prompts.md`](prompts.md). I reviewed, ran and checked each change on a
device.

---

## Author

**Sumaiya Akter Runa**, Flutter developer, Chattogram, Bangladesh

[GitHub](https://github.com/sumaiya-akter-runa) ·
[LinkedIn](https://www.linkedin.com/in/sumaiya-akter-runa-69b8b624a/) ·
runaakter3301@gmail.com
