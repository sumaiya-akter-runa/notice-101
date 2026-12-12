# Notice 101

> A calm, scannable notice board for students. Unread notices stand out, tapping
> one opens it in place and marks it read instantly, and a failed save rolls back
> kindly with a Retry.

![Flutter](https://img.shields.io/badge/Flutter-Dart%203-0891B2)
![State](https://img.shields.io/badge/state-Riverpod%20codegen-0F2530)
![Analyze](https://img.shields.io/badge/flutter%20analyze-clean-2E7D32)
![Languages](https://img.shields.io/badge/i18n-English%20%7C%20বাংলা-E5484D)

Built for the 10 Minute School Junior Product Engineer (Flutter) assessment.
Mock data only. No real API keys.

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

**30-second screen recording:** <link or `docs/demo.mp4`>

---

## Features

**Must have**

- Notices fetched through a repository from a mock API (Dio adapter, 5 second delay)
- All / Unread filter chips with an animated unread count
- Pull to refresh
- Optimistic mark-as-read on open, with rollback if the save fails
- Mark all read, with rollback and double-tap protection
- In-place expansion (no detail screen)
- Read state survives an app restart (`shared_preferences`)
- Loading (skeleton), Empty, Error + Retry, and "You're all caught up" states

**Bonus**

- Category filter chips (Exams, Classes, General), combinable with Unread
- Attachment chip that opens the link when a notice has one

**Extras**

- English and Bangla, light and dark mode
- Reduce-motion support: animations switch off when the device asks
- A debug menu to trigger failures on demand

---

## Quick start

```bash
flutter pub get
dart run build_runner build
flutter run
```

```bash
flutter analyze   # No issues found
flutter test      # 4 tests pass
```

Requires the latest stable Flutter with Dart 3. Tested on an Android phone.

---

## How to see every state

| State | How to trigger |
|---|---|
| Loading | Open the app. The skeleton shows for 5 seconds (`kMockDelay`). |
| Empty | Set `kMockReturnEmpty = true` in `mock_config.dart`, then hot restart. |
| Error | Bug icon in the app bar → **Fail next load**, then reopen or Retry. |
| Rollback | Bug icon → **Fail next save**, then tap an unread notice. |
| Caught up | Open the Unread filter and read everything. |

The debug switch makes the **next** load or save fail **once**, then resets. It
is only visible in debug builds.

---

## Architecture

```
lib/
  core/                 theme, router, constants, debug menu
  features/notices/
    domain/             Notice, repository interface, failures (pure Dart)
    data/               mock Dio adapter, DTO, local store, repository impl
    presentation/       Riverpod controller, screen, widgets
```

```
presentation  ───►  domain  ◄───  data
(UI, controller)    (contracts)   (mock API, storage)
```

- **Screens never import the data layer.** The UI only knows the
  `NoticeRepository` interface from `domain`.
- `main.dart` is the composition root: it builds the Dio client with the mock
  adapter and overrides `noticeRepositoryProvider`.
- Swapping the mock for a real API means replacing one adapter. No UI change.

### Tech

| Need | Choice |
|---|---|
| State | `flutter_riverpod` + `riverpod_annotation` (codegen) |
| Routing | `go_router` |
| Networking | `dio` with a custom mock `HttpClientAdapter` |
| Models | `freezed` |
| Storage | `shared_preferences` |
| i18n | `easy_localization` (EN, BN) |

---

## How optimistic update works

```
tap ─► flip to read now ─► add id to pendingIds ─► save in background
                                                      │
                          success ◄───────────────────┤
                          clear pending               │
                                                      ▼
                          failure ─► restore previous value ─► snackbar + Retry
```

- `pendingIds` is a `Set`, so a second tap on the same notice is ignored.
- **Mark all read** keeps a snapshot of the whole list and restores it if the
  save fails. A flag blocks a second tap while the request runs.
- The user never sees a raw error, only "Couldn't mark as read" and Retry.

---

## Design decisions

- **Unread is obvious without colour alone.** Four cues: bold title, a text
  "New" badge, a left accent bar, and a tinted background. Read cards fade.
  Screen readers hear "New" before the title.
- **Palette.** I used the brief's suggested palette. All colours live in one
  `ThemeExtension`, so a brand palette can be dropped in by editing one file.
  Dark mode colours are my own.
- **Calm motion.** Animations are 150 to 300 ms, defined once in `AppMotion`,
  and disabled when the device has reduce-motion on.
- **Dio adapter instead of a fake class.** Everything above the adapter behaves
  as if it talks to a real server, and errors are real `DioException`s.
- **Domain failures.** The repository turns Dio errors into `NoticeFailure`, so
  the UI never depends on Dio.
- **`hours_ago` in mock JSON.** The brief's `published_at` is only a time of
  day, but the design shows "2 h ago" and "Yesterday". The mock API converts
  `hours_ago` into a real timestamp, so relative times stay correct on any day.
- **Server or local.** A notice is read if the server says so **or** the local
  store remembers it, which is what makes read state survive a restart.
- **Riverpod retry disabled.** Riverpod 3 retries failed providers
  automatically, which would delay the error state. I turned it off on the
  controller.
- **No hard-coded user text.** Every string goes through typed translation key
  constants (`TKeys`), namespaced under `notices.`.

---

## Testing

| Test | What it proves |
|---|---|
| Mock adapter: list | `GET /notices` returns 12 notices |
| Mock adapter: read | Marking one read changes the next unread `GET` |
| Mock adapter: failure | The debug switch fails once, then recovers |
| Read store | Read ids survive a new store instance (simulated restart) |

---

## Integrating into an existing app

1. Expose `NoticesScreen` or its route from `AppRouter`.
2. Override `noticeRepositoryProvider` with a repository backed by your real API.
3. Replace the values in `AppColors` with your brand tokens.
4. Merge `assets/translations` keys. They are namespaced under `notices.`, so
   they will not clash with an existing translation file.

---

## What I cut

- Swipe to mark read or unread with undo (bonus)
- Widget and golden tests for the card, rollback and filters
- Android package id is still the Flutter default (`com.example`)

## With more time

- Swipe actions with undo
- Widget tests covering rollback, filters and double taps
- A pagination-ready API contract
- A full screen reader pass on a device
- Replace the debug menu with a build flavor

---

## AI usage

I used Claude for planning, code and debugging. Every prompt is listed in order in
[`prompts.md`](prompts.md). I ran every step on a device, fixed the errors it
produced (file name mismatches, a misplaced `pubspec` section, a misplaced file),
and can explain each file and decision.

## Author

**Sumaiya Akter Runa**, Junior Flutter Developer
<GitHub link> · <LinkedIn link> · runaakter3301@gmail.com