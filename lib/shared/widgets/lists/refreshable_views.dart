import 'package:flutter/material.dart';

/// Refreshable list view with pull-to-refresh
class RefreshableListView<T> extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final List<T> items;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final Widget? emptyState;
  final EdgeInsetsGeometry? padding;
  final Widget? separator;

  const RefreshableListView({
    super.key,
    required this.onRefresh,
    required this.items,
    required this.itemBuilder,
    this.emptyState,
    this.padding,
    this.separator,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && emptyState != null) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: MediaQuery.of(context).size.height * 0.7, child: emptyState!),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: padding ?? const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (context, index) => separator ?? const SizedBox(height: 12),
        itemBuilder: (context, index) => itemBuilder(context, items[index], index),
      ),
    );
  }
}

/// Refreshable grid view
class RefreshableGridView<T> extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final List<T> items;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final int crossAxisCount;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final Widget? emptyState;
  final EdgeInsetsGeometry? padding;

  const RefreshableGridView({
    super.key,
    required this.onRefresh,
    required this.items,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.crossAxisSpacing = 12,
    this.mainAxisSpacing = 12,
    this.emptyState,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && emptyState != null) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: MediaQuery.of(context).size.height * 0.7, child: emptyState!),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        padding: padding ?? const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) => itemBuilder(context, items[index], index),
      ),
    );
  }
}
