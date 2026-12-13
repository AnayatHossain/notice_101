import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// Branded pull-to-refresh wrapper backed by `pull_to_refresh` (`SmartRefresher`).
class AppRefreshIndicator extends StatefulWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<AppRefreshIndicator> createState() => _AppRefreshIndicatorState();
}

class _AppRefreshIndicatorState extends State<AppRefreshIndicator> {
  late final RefreshController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RefreshController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    try {
      await widget.onRefresh();
      _controller.refreshCompleted();
    } catch (_) {
      _controller.refreshFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SmartRefresher(
      controller: _controller,
      enablePullDown: true,
      header: WaterDropMaterialHeader(
        backgroundColor: colorScheme.primary,
        color: colorScheme.onPrimary,
      ),
      onRefresh: _handleRefresh,
      child: widget.child,
    );
  }
}
