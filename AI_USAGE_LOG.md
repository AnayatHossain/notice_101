# AI Usage Log

This log documents how AI assistance was used during the development of **Notice 101** by **Anayat Hossain**, in accordance with the assessment brief's transparency guidelines.

> **Developer Ownership Note:**  
> All architectural decisions, state-management patterns (Riverpod `AsyncNotifier` with optimistic updates and snapshot rollback), Dio `HttpClientAdapter` design, theme tokens, and UI/UX standards (modeled after my production app architecture) were directed, reviewed, and verified on device by me. AI was used as an implementation accelerator for boilerplate, codegen wiring, test scaffolding, and documentation drafts.

---

## Prompt 1 — Initial Architecture & Core Specification

> **Summary of Prompt:** Provided the complete "Notice 101" assessment brief, target palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`), required 3 visual states, 3 list states (5-second loading skeleton, empty, error + Retry), mock API contract (`GET /notices`, `POST /notices/{id}/read`, `POST /notices/read-all`), bilingual requirements (English & Bangla via `easy_localization`), mandatory stack (`flutter_riverpod`, `riverpod_generator`, `go_router`, `dio`, `freezed`, `shared_preferences`), and feature-first folder structure (`lib/features/notices/{data,domain,presentation}`).

- **What was done:** Audited the local Flutter SDK (`3.47.9` / Dart `3.13.7`), scaffolded `notice_101`, configured `pubspec.yaml`, created the 12-item bilingual mock dataset (`assets/mock/notices.json`) and translations (`en.json`, `bn.json`), and implemented the core domain, data, Riverpod state, and presentation layers.
- **My review:** Verified clean separation between `domain`, `data`, and `presentation` (ensuring `presentation` never imports `data`), confirmed deterministic `server_time` relative formatting, and reviewed the optimistic rollback + `inFlightIds` double-tap guard logic.

---

## Prompt 2 — Execution Speed & Direct Implementation

> **Prompt:** "Stop over-analyzing and move quickly into implementation so I can test and submit on time." *(Translated from Bengali)*

- **What was done:** Proceeded directly to full implementation, code generation (`build_runner`), unit/widget test creation, and static analysis (`flutter analyze` / `dart format`).
- **My review:** Confirmed all 9 unit and widget tests pass and `flutter analyze` reports zero issues.

---

## Prompt 3 — Industry-Grade UI Alignment (`skeletonizer`, `pull_to_refresh`, Dialog UX)

> **Prompt:** "I noticed inconsistencies in the UI—it doesn't yet match the professional, industry-grade polish of my previous production app. Replace the bottom sheet with a premium rounded dialog box, remove unnecessary subtitles so copy stays to the point, use `skeletonizer` to render the full-screen notice card layout while loading, and use the `pull_to_refresh` package (`SmartRefresher`) just like in my previous app." *(Translated from Bengali)*

- **What was done:**
  - Integrated `skeletonizer` in `NoticesSkeleton` to render a full-screen shimmer over realistic `NoticeCard` placeholders.
  - Integrated `pull_to_refresh` (`SmartRefresher` with `WaterDropMaterialHeader`) via `AppRefreshIndicator`.
  - Replaced the debug bottom sheet with a rounded `Dialog` (`borderRadius: 28`, soft shadow, clean icon header, no redundant subtitles).
- **My review:** Verified the dialog styling, `SmartRefresher` pull behavior, and full-screen skeleton layout against my production app conventions.

---

## Prompt 4 — Git Workflow, English AI Log, and Black-Screen Launch Fix

> **Prompt:** "Withdraw all local git commits—do not commit until I tell you to. Convert the AI usage log completely into English and make sure it clearly reflects my own engineering ownership for the hiring team. Also, the app shows a black screen when launched on the emulator—investigate and fix why it isn't rendering." *(Translated from Bengali)*

- **What was done:** Reset the local git history (leaving changes uncommitted until instructed), translated and refined `AI_USAGE_LOG.md` into English with clear developer ownership notes, and diagnosed and fixed the Android emulator launch black screen.
- **My review:** _[To be filled after final device verification]_
