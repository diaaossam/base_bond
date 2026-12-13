class CompareProductsParams {
  CompareProductsParams(List<num> ids) : ids = normalize(ids);

  static const int minimum = 2;
  static const int maximum = 4;

  final List<num> ids;

  static List<num> normalize(List<num> ids) {
    final seen = <num>{};
    final distinct = <num>[];
    for (final id in ids) {
      if (id <= 0 || !seen.add(id)) continue;
      distinct.add(id);
      if (distinct.length == maximum) break;
    }
    return List<num>.unmodifiable(distinct);
  }

  Map<String, dynamic> toJson() {
    if (ids.length < minimum || ids.length > maximum) {
      throw ArgumentError('Compare requires 2 to 4 distinct product ids');
    }
    return {'ids[]': ids};
  }
}
