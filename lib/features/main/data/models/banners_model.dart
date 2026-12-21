import 'banner_positions.dart';

class BannersModel {
  BannersModel({
    this.id,
    this.rawId,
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
    if (json is! Map) {
      ids = const <num>[];
      return;
    }
    final idsFromJson = <num>[];
    rawId = _rawId(json['id']);
    id = _number(json['id']);
    title = _text(json['title']);
    description = _text(json['description']);
    image = _text(json['image']);
    imageUrl = _text(json['image_url']);
    videoUrl = json['video_url'];
    targetUrl = _text(json['target_url']);
    redirectType = _text(json['redirect_type']);
    redirectId = _number(json['redirect_id']);
    redirectUrl = _text(json['redirect_url']);
    redirectPath = _text(json['redirect_path']);
    type = _text(json['type']);
    position = _text(json['position']);
    displayOrder = _number(json['display_order']);
    startDate = _text(json['start_date']);
    endDate = _text(json['end_date']);
    isActive = _bool(json['is_active']);
    status = _text(json['status']);
    if (json['products'] is List) {
      for (final item in json['products'] as List) {
        if (item is Map) {
          final productId = _number(item['id']);
          if (productId != null) {
            idsFromJson.add(productId);
          }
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
  String? rawId;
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

  String? get normalizedPosition => normalizeBannerPositionValue(position);

  BannerPosition? get parsedBannerPosition => BannerPosition.tryParse(position);

  InterstitialPosition get resolvedInterstitialPosition =>
      InterstitialPosition.resolve(position);

  bool get isSlider => normalizedType == 'slider';

  bool get isBanner => normalizedType == 'banner';

  bool get isPopup => normalizedType == 'popup';

  bool get isInterstitial => normalizedType == 'interstitial';

  bool get isCarouselItem => isSlider;

  bool get isOverlay => isPopup || isInterstitial;

  int get normalizedDisplayOrder => displayOrder?.toInt() ?? 0;

  num get sortableDisplayOrder => displayOrder ?? 0;

  /// Uses `image` first with `image_url` as a safe fallback, validating that
  /// the resolved URL is a well-formed HTTP/HTTPS URL.
  String? get resolvedImageUrl {
    final primary = _validHttpUrl(image);
    if (primary != null) return primary;
    return _validHttpUrl(imageUrl);
  }

  /// Stable key for deduplication and session tracking across numeric and
  /// string-based IDs.
  String get stableKey {
    final idKey = rawId?.trim();
    if (idKey != null && idKey.isNotEmpty) {
      return '${normalizedType ?? 'unknown'}:id:$idKey';
    }
    if (id != null) {
      return '${normalizedType ?? 'unknown'}:id:$id';
    }
    return '${normalizedType ?? 'unknown'}:'
        '${normalizedPosition ?? ''}:'
        '$sortableDisplayOrder:'
        '${resolvedImageUrl ?? image ?? imageUrl ?? ''}:'
        '${title ?? ''}:'
        '${description ?? ''}';
  }

  /// Returns `true` when the banner satisfies `is_active`, `status`,
  /// `start_date`, and `end_date` constraints at [now].
  bool isEligibleAt([DateTime? now]) {
    if (isActive == false) return false;

    final normalizedStatus = status?.trim().toLowerCase();
    if (normalizedStatus != null &&
        normalizedStatus.isNotEmpty &&
        !_activeStatuses.contains(normalizedStatus)) {
      return false;
    }

    final reference = now ?? DateTime.now();
    final start = _parseDate(startDate, isEndDate: false);
    final end = _parseDate(endDate, isEndDate: true);

    if (start != null && end != null) {
      final normalizedStart = start.isUtc ? start : start.toUtc();
      final normalizedEnd = end.isUtc ? end : end.toUtc();
      if (normalizedEnd.isBefore(normalizedStart)) {
        return false;
      }
    }

    if (start != null) {
      final cmpNow = start.isUtc ? reference.toUtc() : reference.toLocal();
      if (cmpNow.isBefore(start)) return false;
    }

    if (end != null) {
      final cmpNow = end.isUtc ? reference.toUtc() : reference.toLocal();
      if (cmpNow.isAfter(end)) return false;
    }

    return true;
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id ?? rawId;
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
    final raw = response['data'];
    if (raw is! List) return const [];
    final result = <BannersModel>[];
    for (final item in raw) {
      if (item is Map) {
        result.add(BannersModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return result;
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

const Set<String> _activeStatuses = {
  'active',
  'enabled',
  'published',
  'live',
  '1',
  'true',
};

final RegExp _dateOnlyPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime? _parseDate(String? raw, {required bool isEndDate}) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;

  final dateOnlyMatch = _dateOnlyPattern.firstMatch(value);
  if (dateOnlyMatch != null) {
    final year = int.tryParse(dateOnlyMatch.group(1)!);
    final month = int.tryParse(dateOnlyMatch.group(2)!);
    final day = int.tryParse(dateOnlyMatch.group(3)!);
    if (year == null || month == null || day == null) return null;
    final parsed = isEndDate
        ? DateTime(year, month, day, 23, 59, 59, 999)
        : DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  return DateTime.tryParse(value);
}

String? _validHttpUrl(String? raw) {
  final value = raw?.trim();
  if (value == null ||
      value.isEmpty ||
      RegExp(r'[\s\x00-\x1f\x7f\\]').hasMatch(value)) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri == null ||
      !uri.hasScheme ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  return value;
}

String? _rawId(dynamic value) {
  if (value is num) {
    if (!value.isFinite) return null;
    return value.toString();
  }
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return null;
}

String? _text(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}

num? _number(dynamic value) {
  if (value is num) return value.isFinite ? value : null;
  if (value is String) {
    final parsed = num.tryParse(value.trim());
    return parsed != null && parsed.isFinite ? parsed : null;
  }
  return null;
}

bool? _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) {
    if (value == 1) return true;
    if (value == 0) return false;
    return null;
  }
  if (value is String) {
    switch (value.trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
      case 'active':
        return true;
      case 'false':
      case '0':
      case 'no':
      case 'inactive':
        return false;
      default:
        return null;
    }
  }
  return null;
}
