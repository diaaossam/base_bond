import 'package:equatable/equatable.dart';

import 'product_model.dart';

enum ComparisonValueKind { empty, text, number, boolean, list }

class ComparisonCell extends Equatable {
  const ComparisonCell._({
    required this.kind,
    this.text,
    this.number,
    this.boolean,
    this.items = const [],
  });

  const ComparisonCell.empty() : this._(kind: ComparisonValueKind.empty);

  const ComparisonCell.text(String value)
    : this._(kind: ComparisonValueKind.text, text: value);

  const ComparisonCell.number(num value)
    : this._(kind: ComparisonValueKind.number, number: value);

  const ComparisonCell.boolean(bool value)
    : this._(kind: ComparisonValueKind.boolean, boolean: value);

  const ComparisonCell.list(List<String> value)
    : this._(kind: ComparisonValueKind.list, items: value);

  final ComparisonValueKind kind;
  final String? text;
  final num? number;
  final bool? boolean;
  final List<String> items;

  static ComparisonCell parse(Object? raw) {
    if (raw == null) return const ComparisonCell.empty();
    if (raw is bool) return ComparisonCell.boolean(raw);
    if (raw is num) return ComparisonCell.number(raw);
    if (raw is String) {
      final text = raw.trim();
      if (text.isEmpty) return const ComparisonCell.empty();
      return ComparisonCell.text(text);
    }
    if (raw is List) {
      final items = <String>[];
      for (final item in raw) {
        if (item == null) continue;
        final text = item.toString().trim();
        if (text.isNotEmpty) items.add(text);
      }
      if (items.isEmpty) return const ComparisonCell.empty();
      return ComparisonCell.list(List<String>.unmodifiable(items));
    }
    final text = raw.toString().trim();
    if (text.isEmpty) return const ComparisonCell.empty();
    return ComparisonCell.text(text);
  }

  @override
  List<Object?> get props => [kind, text, number, boolean, items];
}

class ComparisonRow extends Equatable {
  const ComparisonRow({
    required this.key,
    required this.label,
    required this.values,
    required this.isDifferent,
  });

  final String key;
  final String label;
  final List<ComparisonCell> values;
  final bool isDifferent;

  factory ComparisonRow.fromJson(Map<String, dynamic> json, int productCount) {
    final key = json['key']?.toString().trim() ?? '';
    final rawLabel = json['label']?.toString().trim() ?? '';
    return ComparisonRow(
      key: key,
      label: rawLabel.isEmpty ? key : rawLabel,
      values: alignComparisonValues(json['values'], productCount),
      isDifferent: json['is_different'] == true,
    );
  }

  @override
  List<Object?> get props => [key, label, values, isDifferent];
}

List<ComparisonCell> alignComparisonValues(Object? raw, int productCount) {
  final source = raw is List ? raw : const <Object?>[];
  return List<ComparisonCell>.generate(productCount, (index) {
    if (index >= source.length) return const ComparisonCell.empty();
    return ComparisonCell.parse(source[index]);
  });
}

List<ComparisonRow> visibleComparisonRows(
  List<ComparisonRow> rows, {
  required bool differencesOnly,
}) {
  if (!differencesOnly) return rows;
  return [
    for (final row in rows)
      if (row.isDifferent) row,
  ];
}

String formatComparisonNumber(num value) {
  final asDouble = value.toDouble();
  if ((asDouble - asDouble.round()).abs() < 0.000001) {
    return asDouble.round().toString();
  }
  return asDouble.toString();
}

class ProductComparison extends Equatable {
  const ProductComparison({this.products = const [], this.rows = const []});

  final List<ProductModel> products;
  final List<ComparisonRow> rows;

  bool get canDisplay => products.length >= CompareProductsLimits.minimum;

  factory ProductComparison.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final rawProducts = data['products'];
    if (rawProducts is! List) {
      return const ProductComparison();
    }
    final products = <ProductModel>[];
    for (final item in rawProducts) {
      if (item is! Map) {
        throw const FormatException('Comparison product is missing');
      }
      products.add(
        ProductModel.fromJson(
          json: Map<String, dynamic>.from(item),
          isRemote: true,
        ),
      );
    }
    final rawRows = data['rows'];
    final rows = <ComparisonRow>[];
    if (rawRows is List) {
      for (final item in rawRows) {
        if (item is! Map) continue;
        final rowJson = Map<String, dynamic>.from(item);
        final label = rowJson['label']?.toString().trim() ?? '';
        if (label.isEmpty) continue;
        rows.add(ComparisonRow.fromJson(rowJson, products.length));
      }
    }
    return ProductComparison(products: products, rows: rows);
  }

  @override
  List<Object?> get props => [
    products.map((product) => product.id).toList(),
    rows,
  ];
}

abstract final class CompareProductsLimits {
  static const int minimum = 2;
  static const int maximum = 4;
}
