import 'package:material_ui/material_ui.dart';

/// Renders a refreshable, lazily loaded list with pagination controls.
class CustomPaginatedListWidget<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;
  final Future<void> Function()? onRefresh;
  final bool hasMore;
  final bool isLoadingMore;
  final String? paginationError;
  final VoidCallback? onRetryPagination;
  final Widget? header;
  final Widget? emptyState;
  final EdgeInsetsGeometry padding;
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  const CustomPaginatedListWidget({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.hasMore,
    required this.isLoadingMore,
    this.onRefresh,
    this.paginationError,
    this.onRetryPagination,
    this.header,
    this.emptyState,
    this.padding = EdgeInsets.zero,
    this.separatorBuilder,
  });

  @override
  State<CustomPaginatedListWidget<T>> createState() =>
      _CustomPaginatedListWidgetState<T>();
}

class _CustomPaginatedListWidgetState<T>
    extends State<CustomPaginatedListWidget<T>> {
  static const _loadMoreThreshold = 240.0;
  late final ScrollController _scrollController;
  bool _loadMoreRequested = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void didUpdateWidget(CustomPaginatedListWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoadingMore && !widget.isLoadingMore) {
      _loadMoreRequested = false;
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final footerCount = widget.isLoadingMore || widget.paginationError != null
        ? 1
        : 0;
    final hasItems = widget.items.isNotEmpty;

    return RefreshIndicator(
      onRefresh: widget.onRefresh ?? () async {},
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (widget.header != null) SliverToBoxAdapter(child: widget.header),
          if (!hasItems && widget.emptyState != null)
            SliverFillRemaining(hasScrollBody: false, child: widget.emptyState)
          else if (hasItems)
            SliverPadding(
              padding: widget.padding,
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  if (index < widget.items.length) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        widget.itemBuilder(context, widget.items[index], index),
                        if (widget.separatorBuilder != null &&
                            index < widget.items.length - 1)
                          widget.separatorBuilder!(context, index),
                      ],
                    );
                  }
                  return _buildFooter(context);
                }, childCount: widget.items.length + footerCount),
              ),
            ),
          if (!hasItems && widget.emptyState == null)
            const SliverFillRemaining(hasScrollBody: false),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    if (widget.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              widget.paginationError ?? 'Unable to load more transactions.',
              textAlign: TextAlign.center,
            ),
          ),
          if (widget.onRetryPagination != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: widget.onRetryPagination,
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadMoreRequested) return;
    if (!widget.hasMore ||
        widget.isLoadingMore ||
        widget.paginationError != null) {
      return;
    }
    if (_scrollController.position.extentAfter <= _loadMoreThreshold) {
      _loadMoreRequested = true;
      widget.onLoadMore();
    }
  }
}
