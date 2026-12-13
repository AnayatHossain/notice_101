# Codebase Walkthrough (Interview Defense Guide)

This document explains what every file in `lib/` does and why it exists.

## App Entry & Core
- `lib/main.dart`: Initializes Flutter bindings, `EasyLocalization` (`en` and `bn`), and `SharedPreferences`, then overrides `sharedPreferencesProvider` inside `ProviderScope`.
- `lib/app.dart`: Root `ConsumerWidget` building `MaterialApp.router` with `AppTheme.light`, `AppTheme.dark`, `appThemeModeProvider`, `appRouterProvider`, and localization delegates.
- `lib/core/const/app_colors.dart`: Centralizes the `#0891B2` / `#E6F6FA` / `#0F2530` / `#E5484D` palette plus dark-mode surfaces.
- `lib/core/const/app_constants.dart`: Holds `kMockLoadDelay` (5s), `kMockSaveDelay` (500ms), asset path, and `SharedPreferences` keys.
- `lib/core/theme/app_spacing.dart`: `ThemeExtension<AppSpacing>` so padding, gaps, and radii come from the theme (`context.spacing`).
- `lib/core/theme/app_theme.dart`: Builds Light and Dark `ThemeData` with `Plus Jakarta Sans` + `Hind Siliguri` fallback for crisp Bangla rendering.
- `lib/core/di/app_providers.dart`: Wires `SharedPreferences`, `NoticesLocalDatasource`, `MockNoticesAdapter`, `Dio`, `NoticesRepositoryImpl`, and `AppThemeMode` so `presentation/` never imports `data/`.
- `lib/core/router/app_router.dart`: Single-route `GoRouter` pointing `/` to `NoticesScreen`.
- `lib/core/utils/relative_time_formatter.dart`: Formats `publishedAt` deterministically against `serverTime` into localized strings (`2 h ago`, `Yesterday`, `Mon`).
- `lib/core/widgets/app_snackbar.dart`: Centralized floating dark snackbar with orange action button (`RETRY` / `UNDO`).

## Notices Feature
### Domain (`lib/features/notices/domain/`)
- `entities/notice.dart`: Freezed `Notice`, `NoticesPayload`, `NoticeCategory`, and `NoticeFilter` enum.
- `repositories/notices_repository.dart`: Abstract interface defining `fetchNotices`, `markAsRead`, `markAsUnread`, `markAllAsRead`, and debug failure toggles.

### Data (`lib/features/notices/data/`)
- `models/notice_dto.dart`: Freezed + `json_serializable` DTOs (`NoticeDto`, `NoticesResponseDto`) that map JSON snake_case fields to domain entities via `.toDomain()`.
- `datasources/notices_local_datasource.dart`: Reads and writes `readIds` and `unreadOverrideIds` in `SharedPreferences` so read state survives app restarts.
- `datasources/mock_notices_adapter.dart`: Custom Dio `HttpClientAdapter` serving `assets/mock/notices.json`, maintaining in-memory read flags, supporting `GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`, `POST /notices/{id}/unread`, `POST /notices/read-all`, and one-shot `failNextLoad` / `failNextSave` debug flags.
- `repositories/notices_repository_impl.dart`: Implements `NoticesRepository` using `Dio` + `NoticesLocalDatasource`.

### Presentation (`lib/features/notices/presentation/`)
- `providers/notices_providers.dart`: Riverpod `AsyncNotifier` (`NoticesController`) managing `NoticesViewState`, optimistic updates with snapshot rollback, and `inFlightIds` double-tap protection.
- `screens/notices_screen.dart`: Single-screen UI with header, unread badge, Mark all read, EN/BN toggle, light/dark toggle, debug sheet, filter chips, and `RefreshIndicator`.
- `widgets/notice_card.dart`: Animated expandable card with category icon tile, bold title + `"New"` badge for unread, faded styling for read, attachment chip, and `Dismissible` swipe-to-toggle.
- `widgets/notices_skeleton.dart`: 5-row pulsing skeleton placeholder shown during the 5-second load.
- `widgets/notices_state_views.dart`: Empty (`No notices yet` / `You're all caught up`) and Error (`Couldn't load notices` + Retry) views.
