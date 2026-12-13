# 30-Second Demo Recording Script

1. **0:00 – 0:05 | Loading State:** Launch app → show the 5-row skeleton placeholder for 5 seconds, then notices appear with unread items bold + `"New"` badge.
2. **0:05 – 0:10 | In-Place Expand & Optimistic Read:** Tap an unread notice (`Class rescheduled`) → card expands inline, `"New"` badge disappears, unread count badge decrements immediately.
3. **0:10 – 0:15 | Filter Chips:** Tap **Unread**, then **Exams**, then **All**.
4. **0:15 – 0:22 | Rollback & Retry:** Tap the debug bug icon → toggle **Fail next save** → tap an unread notice → show `"Couldn't mark as read"` snackbar with orange **RETRY** → tap **RETRY** to succeed.
5. **0:22 – 0:27 | Error State & Recovery:** Tap debug bug icon → toggle **Fail next load** → pull to refresh → show `"Couldn't load notices"` → tap **Retry**.
6. **0:27 – 0:30 | Bangla & Dark Mode:** Tap **BN** to switch to Bangla and tap the moon icon to show Dark Mode.

## Required Screenshots (`docs/screenshots/`)
- `01_loading_skeleton.png`
- `02_notices_light.png`
- `03_notice_opened_in_place.png`
- `04_save_failed_rollback.png`
- `05_empty_state.png`
- `06_error_state.png`
- `07_bangla_locale.png`
- `08_dark_mode.png`
