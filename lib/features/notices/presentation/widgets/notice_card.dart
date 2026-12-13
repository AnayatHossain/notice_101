import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/relative_time_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/notice.dart';

/// Scannable notice card supporting in-place expansion, unread emphasis
/// without colour alone, optional attachment chip, and swipe-to-toggle read.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.serverTime,
    required this.isExpanded,
    required this.isBusy,
    required this.onTap,
    required this.onSwipeToggle,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool isExpanded;
  final bool isBusy;
  final VoidCallback onTap;
  final Future<void> Function() onSwipeToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final lang = context.locale.languageCode;

    final isUnread = !notice.isRead;
    final cardColor = isUnread
        ? colorScheme.surface
        : colorScheme.surfaceContainerHighest;
    final borderColor = isExpanded
        ? colorScheme.primary.withValues(alpha: 0.45)
        : (isUnread
              ? colorScheme.outlineVariant
              : colorScheme.outlineVariant.withValues(alpha: 0.55));

    final relativeTime = RelativeTimeFormatter.format(
      publishedAt: notice.publishedAt,
      serverTime: serverTime,
    );
    final categoryLabel = _categoryLabel(notice.category).tr();

    return Dismissible(
      key: ValueKey('dismiss_${notice.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onSwipeToggle();
        // Keep the card in the list; state updates reactively.
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.symmetric(horizontal: spacing.lg),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(spacing.cardRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isUnread
                  ? Icons.mark_email_read_outlined
                  : Icons.mark_email_unread_outlined,
              color: colorScheme.primary,
            ),
            SizedBox(width: spacing.sm),
            Text(
              isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr(),
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(spacing.cardRadius),
          border: Border.all(color: borderColor, width: isUnread ? 1.2 : 1.0),
          boxShadow: isUnread
              ? [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(spacing.cardRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(spacing.cardRadius),
            onTap: isBusy ? null : onTap,
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _CategoryIconTile(
                        category: notice.category,
                        isUnread: isUnread,
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.localizedTitle(lang),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isUnread
                                    ? colorScheme.onSurface
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              '$relativeTime · $categoryLabel',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isUnread
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurfaceVariant.withValues(
                                        alpha: 0.75,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnread) ...[
                        SizedBox(width: spacing.sm),
                        _NewBadge(),
                      ],
                    ],
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: EdgeInsets.only(top: spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.6,
                            ),
                          ),
                          SizedBox(height: spacing.md),
                          Text(
                            notice.localizedBody(lang),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.55,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          if (notice.link != null) ...[
                            SizedBox(height: spacing.md),
                            _AttachmentChip(link: notice.link!),
                          ],
                        ],
                      ),
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 220),
                    sizeCurve: Curves.easeOutCubic,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _categoryLabel(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.exams:
        return 'category_exams';
      case NoticeCategory.classes:
        return 'category_classes';
      case NoticeCategory.general:
        return 'category_general';
    }
  }
}

class _CategoryIconTile extends StatelessWidget {
  const _CategoryIconTile({required this.category, required this.isUnread});

  final NoticeCategory category;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = _accentColor(category, colorScheme);

    return Opacity(
      opacity: isUnread ? 1.0 : 0.55,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(spacing.iconTileRadius),
        ),
        child: Icon(_iconForCategory(category), color: accent, size: 22),
      ),
    );
  }

  IconData _iconForCategory(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.exams:
        return Icons.campaign_rounded;
      case NoticeCategory.classes:
        return Icons.videocam_rounded;
      case NoticeCategory.general:
        return Icons.notifications_none_rounded;
    }
  }

  Color _accentColor(NoticeCategory category, ColorScheme colorScheme) {
    switch (category) {
      case NoticeCategory.exams:
        return colorScheme.primary;
      case NoticeCategory.classes:
        return AppColors.classesAccent;
      case NoticeCategory.general:
        return AppColors.generalAccent;
    }
  }
}

class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'badge_new'.tr(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.link});

  final String link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ActionChip(
      avatar: Icon(
        Icons.attach_file_rounded,
        size: 16,
        color: colorScheme.primary,
      ),
      label: Text(
        'attachment_label'.tr(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.65),
      side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.25)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: link));
        if (!context.mounted) return;
        AppSnackbar.showInfo(
          context,
          message: 'attachment_copied'.tr(namedArgs: {'link': link}),
        );
      },
    );
  }
}
