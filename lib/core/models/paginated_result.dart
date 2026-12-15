/// Represents one page of strongly typed API data.
class PaginatedResult<T> {
  final List<T> items;
  final int currentPage;
  final bool hasMore;

  const PaginatedResult({
    required this.items,
    required this.currentPage,
    required this.hasMore,
  });
}
