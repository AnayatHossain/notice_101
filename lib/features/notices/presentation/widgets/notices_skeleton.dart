import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';

/// Full-screen skeleton placeholder powered by `skeletonizer`, mirroring the
/// exact NoticeCard layout during the 5-second mock API load.
class NoticesSkeleton extends StatelessWidget {
  const NoticesSkeleton({super.key});

  static final DateTime _placeholderTime = DateTime.parse(
    '2026-12-09T21:00:00+06:00',
  );

  static final List<Notice> _placeholders = [
    Notice(
      id: 'skel_1',
      category: NoticeCategory.exams,
      titleEn: 'Exam routine published for Batch 2026',
      titleBn: 'ব্যাচ ২০২৬-এর পরীক্ষার রুটিন প্রকাশিত',
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime.parse('2026-12-09T19:00:00+06:00'),
      isRead: false,
    ),
    Notice(
      id: 'skel_2',
      category: NoticeCategory.classes,
      titleEn: 'Class rescheduled to 5:00 PM',
      titleBn: 'ক্লাসের সময় বিকাল ৫টায় পরিবর্তন',
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime.parse('2026-12-09T18:00:00+06:00'),
      isRead: false,
    ),
    Notice(
      id: 'skel_3',
      category: NoticeCategory.exams,
      titleEn: 'Model Test 2 reminder',
      titleBn: 'মডেল টেস্ট ২ অনুস্মারক',
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime.parse('2026-12-09T16:00:00+06:00'),
      isRead: false,
    ),
    Notice(
      id: 'skel_4',
      category: NoticeCategory.classes,
      titleEn: 'Live class recording available now',
      titleBn: 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে',
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime.parse('2026-12-08T19:00:00+06:00'),
      isRead: true,
    ),
    Notice(
      id: 'skel_5',
      category: NoticeCategory.general,
      titleEn: 'Holiday notice for Monday',
      titleBn: 'সোমবার ছুটির বিজ্ঞপ্তি',
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime.parse('2026-12-07T12:00:00+06:00'),
      isRead: true,
    ),
    Notice(
      id: 'skel_6',
      category: NoticeCategory.general,
      titleEn: 'App update available with new fixes',
      titleBn: 'অ্যাপের নতুন সংস্করণ এসেছে',
      bodyEn: '',
      bodyBn: '',
      publishedAt: DateTime.parse('2026-12-06T12:00:00+06:00'),
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: isDark ? AppColors.darkSkeleton : AppColors.lightSkeleton,
        highlightColor: isDark
            ? AppColors.darkBorder
            : AppColors.lightCardUnread,
      ),
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          spacing.md,
          spacing.sm,
          spacing.md,
          spacing.xl,
        ),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _placeholders.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.sm + 4),
        itemBuilder: (context, index) {
          return IgnorePointer(
            child: NoticeCard(
              notice: _placeholders[index],
              serverTime: _placeholderTime,
              isExpanded: false,
              isBusy: false,
              onTap: () {},
              onSwipeToggle: () async {},
            ),
          );
        },
      ),
    );
  }
}
