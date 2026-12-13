import 'package:easy_localization/easy_localization.dart';

/// Formats a notice timestamp deterministically against [serverTime].
///
/// Produces human-friendly labels such as "2 h ago", "Yesterday", or "Mon"
/// using localized keys so both English and Bangla render naturally.
class RelativeTimeFormatter {
  const RelativeTimeFormatter._();

  static String format({
    required DateTime publishedAt,
    required DateTime serverTime,
  }) {
    final diff = serverTime.difference(publishedAt);

    if (diff.inMinutes < 1) {
      return 'time_just_now'.tr();
    }
    if (diff.inHours < 1) {
      return 'time_minutes_ago'.tr(namedArgs: {'count': '${diff.inMinutes}'});
    }
    if (diff.inHours < 24 && _isSameCalendarDay(publishedAt, serverTime)) {
      return 'time_hours_ago'.tr(namedArgs: {'count': '${diff.inHours}'});
    }

    final yesterday = serverTime.subtract(const Duration(days: 1));
    if (_isSameCalendarDay(publishedAt, yesterday)) {
      return 'time_yesterday'.tr();
    }

    if (diff.inDays < 7) {
      return _weekdayKey(publishedAt.weekday).tr();
    }

    return 'time_days_ago'.tr(namedArgs: {'count': '${diff.inDays}'});
  }

  static bool _isSameCalendarDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  static String _weekdayKey(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'weekday_mon';
      case DateTime.tuesday:
        return 'weekday_tue';
      case DateTime.wednesday:
        return 'weekday_wed';
      case DateTime.thursday:
        return 'weekday_thu';
      case DateTime.friday:
        return 'weekday_fri';
      case DateTime.saturday:
        return 'weekday_sat';
      case DateTime.sunday:
        return 'weekday_sun';
      default:
        return 'weekday_mon';
    }
  }
}
