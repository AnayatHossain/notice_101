# Notice 101

A calm, scannable single-screen student notice board built with **Flutter 3.47.9 (Dart 3.13.7)**, **Riverpod** (codegen), **GoRouter**, **Dio** (custom mock `HttpClientAdapter`), **Freezed**, **EasyLocalization** (English & Bangla), and **SharedPreferences**.

---

## Features Implemented

### Core
- **Single-screen notice board** with **All** and **Unread** filter chips, plus an **unread count badge** in the header.
- **In-place expansion**: tapping a notice expands it inline to show the full body text—no separate detail screen.
- **Optimistic mark-as-read & Mark all read**: unread count decrements immediately; if the mock save fails, the state rolls back to unread and displays a dark floating snackbar (`"Couldn't mark as read"`) with an orange **RETRY** action.
- **Double-tap protection**: `inFlightIds` (`Set<String>`) and `isMarkingAllRead` prevent duplicate in-flight mutations for the same notice or bulk action.
- **Persistent read state**: `SharedPreferences` persists read/unread overrides across app restarts, and the mock Dio adapter keeps read flags in memory across requests.
- **Three required list states**:
  - **Loading**: 5-row animated skeleton placeholder visible for the full `kMockLoadDelay` (`5 seconds`).
  - **Empty**: megaphone icon in a soft circle with `"No notices yet"`, plus `"You're all caught up"` when the Unread filter has no unread items.
  - **Error**: warning icon in a soft red circle with `"Couldn't load notices"` and a **Retry** button.
- **Pull to refresh** across list and error states.
- **Light & Dark mode** powered by `ColorScheme` and a custom `AppSpacing` `ThemeExtension`.
- **English & Bangla** localization (`en.json` / `bn.json`) with an instant language toggle in the header and deterministic relative timestamps (`2 h ago`, `Yesterday`, `Mon`) computed against `server_time`.

### Bonus
- **Category filter chips** (`Exams`, `Classes`).
- **Swipe to mark read/unread** with an **UNDO** snackbar.
- **Attachment chip** when a notice includes a `link` (copies the link to clipboard with confirmation).

---

## How to Run

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Generate Riverpod, Freezed, and JSON serialization code:**
   ```bash
   dart run build_runner build -d
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
4. **Run static analysis & tests:**
   ```bash
   dart format .
   flutter analyze
   flutter test
   ```

---

## How to Verify the 3 States & Debug Failure Switch

In **debug mode** (`kDebugMode`), a **bug icon** appears in the top-right header. Tapping it opens the **Debug Failure Switch** bottom sheet:

1. **Loading State (5s skeleton):**
   - Launch the app or pull to refresh. The 5-row skeleton remains visible for `kMockLoadDelay` (`5 seconds`, defined in `lib/core/const/app_constants.dart`).
2. **Error State + Retry:**
   - Open the debug sheet, enable **Fail next load**, then pull to refresh.
   - The `"Couldn't load notices"` error view appears. Tap **Retry** (or pull to refresh) to recover cleanly.
3. **Save Failed (Rollback Snackbar):**
   - Open the debug sheet, enable **Fail next save**, then tap an unread notice (or **Mark all read**).
   - The UI optimistically marks it read, then rolls back to unread after `500 ms` and shows `"Couldn't mark as read"` with an orange **RETRY** button. Tapping **RETRY** completes the save.
4. **Empty State:**
   - Temporarily set `"notices": []` in `assets/mock/notices.json` (or return an empty list from the mock response) and hot-restart to verify `"No notices yet"`.

---

## Key Architecture & Design Decisions

- **Feature-first Clean Architecture (`lib/features/notices/{data,domain,presentation}`):**
  - `domain/` holds pure Dart entities (`Notice`, `NoticeCategory`, `NoticeFilter`, `NoticesPayload`) and the `NoticesRepository` interface.
  - `data/` holds `NoticeDto`, `MockNoticesAdapter` (custom Dio `HttpClientAdapter`), `NoticesLocalDatasource` (`SharedPreferences`), and `NoticesRepositoryImpl`.
  - `presentation/` holds `NoticesController` (`AsyncNotifier`), `NoticesScreen`, and widgets. **Presentation never imports `data/`**—dependency wiring lives in `lib/core/di/app_providers.dart`.
- **Dio `HttpClientAdapter` vs plain fake class:** Using a real `Dio` instance with a custom `HttpClientAdapter` exercises real HTTP request/response serialization, query parameters (`?filter=unread`), and status codes while remaining 100% offline and deterministic.
- **Deterministic relative time:** `RelativeTimeFormatter` compares `published_at` against `server_time` from the payload rather than `DateTime.now()`, ensuring `"2 h ago"`, `"Yesterday"`, and `"Mon"` always render consistently.

### Assumptions & What I Cut
- **Attachment links:** Tapping the attachment chip copies the URL to the clipboard and shows a snackbar instead of adding `url_launcher` native intent handling, keeping dependencies minimal.
- **Real backend / push notifications:** Out of scope; mocked deterministically via `assets/mock/notices.json`.

### What I Would Do With More Time
- Add `url_launcher` to open attachment links directly in an in-app browser.
- Add golden tests for light/dark mode and Bangla typography across screen sizes.
- Add pagination/cursor support on `GET /notices` for larger notice archives.

---

## AI Usage Log

All prompts used during this project are recorded verbatim in chronological order in [`AI_USAGE_LOG.md`](AI_USAGE_LOG.md).

---

## Screenshots & Demo

- Screenshots: [`docs/screenshots/`](docs/screenshots/)
- 30-second recording script: [`docs/DEMO_SCRIPT.md`](docs/DEMO_SCRIPT.md)
- File-by-file interview walkthrough: [`docs/WALKTHROUGH.md`](docs/WALKTHROUGH.md)
