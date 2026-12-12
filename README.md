# Notice 101

A calm notice board for students. Unread notices stand out, tapping a notice
opens it in place and marks it read straight away, and a failed save rolls
back kindly.

Built with Flutter, Riverpod (codegen), go_router, Dio, freezed and
easy_localization. Mock data only, no real API keys.

## How to run

```bash
flutter pub get
dart run build_runner build
flutter run
```

Run the tests with `flutter test`. Analyze with `flutter analyze`.

## What is inside

- Notices list from a mock API (a Dio adapter, answers after 5 seconds)
- All / Unread filter chips, animated unread count, category chips
- Tap a card to expand it in place and mark it read (optimistic update)
- Rollback with a friendly snackbar and Retry when a save fails
- Mark all read with rollback and double-tap protection
- Pull to refresh, skeleton loading, empty, error and "You're all caught up" states
- Attachment chip when a notice has a link
- Read state survives an app restart (shared_preferences)
- English and Bangla, light and dark mode

## How to see each state

| State | How |
|---|---|
| Loading | Open the app, the skeleton shows for 5 seconds (`kMockDelay`) |
| Empty | Set `kMockReturnEmpty = true` in `mock_config.dart`, hot restart |
| Error | Debug menu (bug icon) → "Fail next load", then pull to refresh or reopen |
| Rollback | Debug menu → "Fail next save", then tap an unread notice |

The debug switch fails the next call once, then resets. It is only visible in debug mode.

## Architecture

```
lib/
  core/        theme, router, constants, shared widgets, debug menu
  features/notices/
    domain/        Notice, repository interface, failures (pure Dart)
    data/          mock Dio adapter, DTO, local store, repository impl
    presentation/  controller (Riverpod), screen, widgets
```

Screens never import the data layer. The repository is provided through a
Riverpod provider that `main.dart` overrides, so a real API replaces the mock
without touching the UI.

## Key decisions

- **Dio mock adapter** instead of a fake class: everything above it behaves as
  if it talks to a real server, and errors are real `DioException`s.
- **Domain failures**: the repository turns Dio errors into `NoticeFailure`, so
  the UI never sees a raw error.
- **`hours_ago` in mock JSON**: the brief's `published_at` is only a time, but
  the design shows "2 h ago" and "Yesterday". The mock API turns `hours_ago`
  into a real timestamp, so relative times stay correct on any day.
- **Unread without colour alone**: bold title, a text "New" badge, a left
  accent bar and a tinted background. Screen readers hear "New".
- **Palette**: the brief's suggested palette. All colours live in one
  `ThemeExtension`, so a brand palette (for example 10 Minute School's) can be
  swapped in one file. Dark mode colours are my own.
- **Calm motion**: short animations (150 to 300 ms) kept in `AppMotion`, and they
  are turned off when the device has "reduce motion" on.
- **Riverpod retry off**: Riverpod 3 retries failed providers by itself, which
  would delay the error state, so retry is disabled on the controller.
- **Merge read state**: a notice is read if the server says so or the local
  store remembers it, so read state survives a restart.

## Integrating into an existing app

Expose `NoticesScreen` (or its route), override `noticeRepositoryProvider` with
a real repository, and replace the colours in `AppColors`. Translation keys are
namespaced under `notices.` to avoid clashing with an existing translation file.

## What I cut

- Swipe to mark read or unread with undo (bonus)
- Widget and golden tests (only the mock API and read store are tested)
- Package ID is still the Flutter default (`com.example`)

## With more time

- Swipe actions with undo
- Widget tests for the card, rollback and filters
- A real pagination-ready API contract
- Accessibility pass with a screen reader on a device

## AI usage

See [prompts.md](prompts.md). I used Claude for planning, code and debugging,
and I reviewed and ran every step myself.