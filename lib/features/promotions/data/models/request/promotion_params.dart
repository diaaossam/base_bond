import '../../../../../core/global_models/pagination_params.dart';

class PromotionParams extends PaginationParams {
  final String? type;

  const PromotionParams({super.page, super.perPage, this.type});

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    if (type != null) 'type': type,
  };
}

class PromotionProductsParams extends PaginationParams {
  final String? role;

  const PromotionProductsParams({super.page, super.perPage, this.role});

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    if (role != null) 'role': role,
  };
}
