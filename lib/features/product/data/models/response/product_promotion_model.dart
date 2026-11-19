class ProductPromotionModel {
  ProductPromotionModel({this.id, this.type, this.label});

  ProductPromotionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] as num?;
    type = json['type'] as String?;
    label = json['label'] as String?;
  }

  num? id;
  String? type;
  String? label;

  Map<String, dynamic> toJson() => {'id': id, 'type': type, 'label': label};
}
