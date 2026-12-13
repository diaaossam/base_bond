class BannersModel {
  BannersModel({
    this.id,
    this.title,
    this.description,
    this.image,
    this.imageUrl,
    this.videoUrl,
    this.targetUrl,
    this.redirectType,
    this.redirectId,
    this.redirectUrl,
    this.redirectPath,
    this.type,
    this.position,
    this.displayOrder,
    this.startDate,
    this.endDate,
    this.isActive,
    this.status,
    this.ids,
  });

  BannersModel.fromJson(dynamic json) {
    final idsFromJson = <num>[];
    id = json['id'];
    title = json['title'];
    description = json['description'];
    image = json['image'];
    imageUrl = json['image_url'];
    videoUrl = json['video_url'];
    targetUrl = json['target_url'];
    redirectType = _text(json['redirect_type']);
    redirectId = _number(json['redirect_id']);
    redirectUrl = _text(json['redirect_url']);
    redirectPath = _text(json['redirect_path']);
    type = json['type'];
    position = json['position'];
    displayOrder = json['display_order'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    isActive = json['is_active'];
    status = json['status'];
    if (json['products'] is List) {
      for (final item in json['products'] as List) {
        if (item is Map && item['id'] is num) {
          idsFromJson.add(item['id'] as num);
        }
      }
    }
    ids = idsFromJson;
  }

  static const supportedTypes = <String>[
    'slider',
    'banner',
    'popup',
    'interstitial',
  ];

  num? id;
  String? title;
  String? description;
  String? image;
  String? imageUrl;
  dynamic videoUrl;
  String? targetUrl;
  String? redirectType;
  num? redirectId;
  String? redirectUrl;
  String? redirectPath;
  String? type;
  String? position;
  num? displayOrder;
  String? startDate;
  String? endDate;
  bool? isActive;
  String? status;
  List<num>? ids;

  String? get normalizedType {
    final value = type?.trim().toLowerCase();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  bool get isSlider => normalizedType == 'slider';

  bool get isBanner => normalizedType == 'banner';

  bool get isPopup => normalizedType == 'popup';

  bool get isInterstitial => normalizedType == 'interstitial';

  bool get isCarouselItem => isSlider || isBanner;

  bool get isOverlay => isPopup || isInterstitial;

  int get normalizedDisplayOrder => displayOrder?.toInt() ?? 0;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['title'] = title;
    map['description'] = description;
    map['image'] = image;
    map['image_url'] = imageUrl;
    map['video_url'] = videoUrl;
    map['target_url'] = targetUrl;
    map['redirect_type'] = redirectType;
    map['redirect_id'] = redirectId;
    map['redirect_url'] = redirectUrl;
    map['redirect_path'] = redirectPath;
    map['type'] = type;
    map['position'] = position;
    map['display_order'] = displayOrder;
    map['start_date'] = startDate;
    map['end_date'] = endDate;
    map['is_active'] = isActive;
    map['status'] = status;
    return map;
  }

  static List<BannersModel> fromJsonList(Map<String, dynamic> response) {
    final List<dynamic> dataList = response['data'] as List<dynamic>;
    return dataList
        .map((item) => BannersModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class BannerParams {
  const BannerParams({this.types = const [], this.position});

  final List<String> types;
  final String? position;

  Map<String, dynamic>? toJson() {
    final normalized = <String>[];
    final seen = <String>{};
    for (final type in types) {
      final value = type.trim().toLowerCase();
      if (value.isEmpty || !seen.add(value)) continue;
      normalized.add(value);
    }
    final place = position?.trim();
    final params = <String, dynamic>{
      if (normalized.length == 1) 'type': normalized.single,
      if (normalized.length > 1) 'type[]': normalized,
      if (place != null && place.isNotEmpty) 'position': place,
    };
    if (params.isEmpty) return null;
    return params;
  }
}

String? _text(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}

num? _number(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim());
  return null;
}
