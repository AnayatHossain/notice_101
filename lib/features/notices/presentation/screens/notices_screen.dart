import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/app_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/notice.dart';
import '../providers/notices_providers.dart';
import '../widgets/notice_card.dart';
import '../widgets/notices_skeleton.dart';
import '../widgets/notices_state_views.dart';

/// Single-screen Notice 101 board with optimistic mark-as-read, in-place
/// expansion, pull-to-refresh, and calm loading/empty/error states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesControllerProvider);
    final spacing = context.spacing;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NoticesHeader(
              unreadCount: noticesAsync.value?.unreadCount ?? 0,
              isMarkingAll: noticesAsync.value?.isMarkingAllRead ?? false,
              onMarkAllRead: () => _handleMarkAllRead(context, ref),
            ),
            _FilterChipBar(
              selected: noticesAsync.value?.filter ?? NoticeFilter.all,
              unreadCount: noticesAsync.value?.unreadCount ?? 0,
              onSelected: (filter) => ref
                  .read(noticesControllerProvider.notifier)
                  .setFilter(filter),
            ),
            SizedBox(height: spacing.sm),
            Expanded(
              child: noticesAsync.when(
                loading: () => const NoticesSkeleton(),
                error: (_, _) => AppRefreshIndicator(
                  onRefresh: () =>
                      ref.read(noticesControllerProvider.notifier).refresh(),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: NoticesErrorView(
                          onRetry: () => ref
                              .read(noticesControllerProvider.notifier)
                              .refresh(),
                        ),
                      ),
                    ),
                  ),
                ),
                data: (viewState) => _NoticesListBody(
                  viewState: viewState,
                  onRefresh: () =>
                      ref.read(noticesControllerProvider.notifier).refresh(),
                  onTapNotice: (notice) =>
                      _handleNoticeTap(context, ref, notice),
                  onSwipeToggle: (notice) =>
                      _handleSwipeToggle(context, ref, notice),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleNoticeTap(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final outcome = await ref
        .read(noticesControllerProvider.notifier)
        .onNoticeTapped(notice.id);
    if (!context.mounted) return;

    if (outcome == NoticeMutationOutcome.failed) {
      AppSnackbar.showAction(
        context,
        message: 'save_failed_single'.tr(),
        actionLabel: 'retry_upper'.tr(),
        onAction: () => _retrySingle(context, ref, notice.id),
      );
    }
  }

  Future<void> _retrySingle(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final outcome = await ref
        .read(noticesControllerProvider.notifier)
        .retryMarkAsRead(id);
    if (!context.mounted) return;
    if (outcome == NoticeMutationOutcome.failed) {
      AppSnackbar.showAction(
        context,
        message: 'save_failed_single'.tr(),
        actionLabel: 'retry_upper'.tr(),
        onAction: () => _retrySingle(context, ref, id),
      );
    }
  }

  Future<void> _handleMarkAllRead(BuildContext context, WidgetRef ref) async {
    final outcome = await ref
        .read(noticesControllerProvider.notifier)
        .markAllRead();
    if (!context.mounted) return;

    if (outcome == NoticeMutationOutcome.failed) {
      AppSnackbar.showAction(
        context,
        message: 'save_failed_all'.tr(),
        actionLabel: 'retry_upper'.tr(),
        onAction: () => _handleMarkAllRead(context, ref),
      );
    } else if (outcome == NoticeMutationOutcome.success) {
      AppSnackbar.showInfo(context, message: 'all_marked_read'.tr());
    }
  }

  Future<void> _handleSwipeToggle(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final wasUnread = !notice.isRead;
    final outcome = await ref
        .read(noticesControllerProvider.notifier)
        .toggleReadStatus(notice.id);
    if (!context.mounted) return;

    if (outcome == NoticeMutationOutcome.failed) {
      AppSnackbar.showAction(
        context,
        message: 'save_failed_single'.tr(),
        actionLabel: 'retry_upper'.tr(),
        onAction: () => _handleSwipeToggle(context, ref, notice),
      );
    } else if (outcome == NoticeMutationOutcome.success) {
      AppSnackbar.showAction(
        context,
        message: wasUnread ? 'marked_as_read'.tr() : 'marked_as_unread'.tr(),
        actionLabel: 'undo'.tr(),
        onAction: () => ref
            .read(noticesControllerProvider.notifier)
            .toggleReadStatus(notice.id),
      );
    }
  }
}

class _NoticesHeader extends ConsumerWidget {
  const _NoticesHeader({
    required this.unreadCount,
    required this.isMarkingAll,
    required this.onMarkAllRead,
  });

  final int unreadCount;
  final bool isMarkingAll;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final repo = ref.watch(noticesRepositoryProvider);
    final isDebugArmed = repo.failNextLoad || repo.failNextSave;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.md,
        spacing.sm,
        spacing.sm,
      ),
      child: Row(
        children: [
          Text(
            'app_title'.tr(),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          if (unreadCount > 0) ...[
            SizedBox(width: spacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'unread_count_label'.tr(namedArgs: {'count': '$unreadCount'}),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const Spacer(),
          TextButton(
            onPressed: unreadCount > 0 && !isMarkingAll ? onMarkAllRead : null,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'mark_all_read'.tr(),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: unreadCount > 0
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          _CompactLanguageButton(),
          IconButton(
            tooltip: 'theme_toggle_tooltip'.tr(),
            visualDensity: VisualDensity.compact,
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
            onPressed: () => ref
                .read(appThemeModeProvider.notifier)
                .toggle(theme.brightness),
          ),
          if (kDebugMode)
            IconButton(
              tooltip: 'debug_tooltip'.tr(),
              visualDensity: VisualDensity.compact,
              icon: Badge(
                isLabelVisible: isDebugArmed,
                backgroundColor: colorScheme.error,
                smallSize: 8,
                child: const Icon(Icons.bug_report_outlined, size: 20),
              ),
              onPressed: () => _showDebugDialog(context, ref),
            ),
        ],
      ),
    );
  }

  void _showDebugDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final repo = ref.read(noticesRepositoryProvider);
            final spacing = context.spacing;
            final theme = Theme.of(context);
            final colorScheme = theme.colorScheme;
            final isDark = theme.brightness == Brightness.dark;

            return Dialog(
              backgroundColor: colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
                side: BorderSide(color: colorScheme.outlineVariant, width: 1.2),
              ),
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.45 : 0.08,
                      ),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.bug_report_rounded,
                        color: colorScheme.primary,
                        size: 26,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    Text(
                      'debug_sheet_title'.tr(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'debug_fail_next_load'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: repo.failNextLoad,
                      onChanged: (value) {
                        repo.setFailNextLoad(value);
                        setDialogState(() {});
                      },
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'debug_fail_next_save'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: repo.failNextSave,
                      onChanged: (value) {
                        repo.setFailNextSave(value);
                        setDialogState(() {});
                      },
                    ),
                    SizedBox(height: spacing.lg),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text('done'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _CompactLanguageButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        final next = context.locale.languageCode == 'en'
            ? const Locale('bn')
            : const Locale('en');
        context.setLocale(next);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Text(
          'language_toggle_label'.tr(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _FilterChipBar extends StatelessWidget {
  const _FilterChipBar({
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    final items = [
      (NoticeFilter.all, 'filter_all'.tr()),
      (
        NoticeFilter.unread,
        unreadCount > 0
            ? '${'filter_unread'.tr()} ($unreadCount)'
            : 'filter_unread'.tr(),
      ),
      (NoticeFilter.exams, 'filter_exams'.tr()),
      (NoticeFilter.classes, 'filter_classes'.tr()),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        children: [
          for (final item in items)
            _FilterPill(
              label: item.$2,
              isSelected: selected == item.$1,
              onTap: () => onSelected(item.$1),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;

    return InkWell(
      borderRadius: BorderRadius.circular(spacing.chipRadius),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(spacing.chipRadius),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _NoticesListBody extends StatelessWidget {
  const _NoticesListBody({
    required this.viewState,
    required this.onRefresh,
    required this.onTapNotice,
    required this.onSwipeToggle,
  });

  final NoticesViewState viewState;
  final Future<void> Function() onRefresh;
  final Future<void> Function(Notice notice) onTapNotice;
  final Future<void> Function(Notice notice) onSwipeToggle;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final filtered = viewState.filteredNotices;

    return AppRefreshIndicator(
      onRefresh: onRefresh,
      child: _buildContent(filtered, spacing),
    );
  }

  Widget _buildContent(List<Notice> filtered, AppSpacing spacing) {
    if (viewState.notices.isEmpty) {
      return NoticesEmptyView(
        title: 'empty_title'.tr(),
        subtitle: 'empty_subtitle'.tr(),
      );
    }

    if (filtered.isEmpty) {
      if (viewState.filter == NoticeFilter.unread) {
        return NoticesEmptyView(
          title: 'unread_empty_title'.tr(),
          subtitle: 'unread_empty_subtitle'.tr(),
          icon: Icons.done_all_rounded,
        );
      }
      return NoticesEmptyView(
        title: 'category_empty_title'.tr(),
        subtitle: 'category_empty_subtitle'.tr(),
        icon: Icons.inbox_outlined,
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.sm,
        spacing.md,
        spacing.xl,
      ),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => SizedBox(height: spacing.sm + 4),
      itemBuilder: (context, index) {
        final notice = filtered[index];
        return NoticeCard(
          key: ValueKey(notice.id),
          notice: notice,
          serverTime: viewState.serverTime,
          isExpanded: viewState.expandedIds.contains(notice.id),
          isBusy:
              viewState.inFlightIds.contains(notice.id) ||
              viewState.isMarkingAllRead,
          onTap: () => onTapNotice(notice),
          onSwipeToggle: () => onSwipeToggle(notice),
        );
      },
    );
  }
}
