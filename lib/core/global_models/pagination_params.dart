class PaginationParams {
  // The API documents zero-based response pages, but not request indexing.
  // Omit page to use the backend default; explicit values pass through unchanged.
  final int? page;
  final int? perPage;

  const PaginationParams({this.page, this.perPage});

  Map<String, dynamic> toJson() {
    if (page != null && page! < 0) {
      throw ArgumentError.value(page, 'page', 'Must not be negative');
    }
    if (perPage != null && (perPage! < 1 || perPage! > 100)) {
      throw ArgumentError.value(
        perPage,
        'perPage',
        'Must be between 1 and 100',
      );
    }
    return {
      if (page != null) 'page': page,
      if (perPage != null) 'perPage': perPage,
    };
  }
}
