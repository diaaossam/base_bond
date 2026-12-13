class BranchesModel {
  BranchesModel({
    this.id,
    this.title,
    this.address,
    this.latitude,
    this.longitude,
    this.status,
  });

  BranchesModel.fromJson(dynamic json) {
    id = json['id'];
    title = json['title'];
    address = json['address'];
    latitude = double.tryParse(json['lat']?.toString() ?? '');
    longitude = double.tryParse(json['lng']?.toString() ?? '');
    status = json['status'];
  }

  num? id;
  String? title;
  String? address;
  double? latitude;
  double? longitude;
  String? status;

  bool get hasValidCoordinates {
    final lat = latitude;
    final lng = longitude;
    if (lat == null || lng == null) return false;
    return lat.isFinite &&
        lng.isFinite &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;
  }

  static List<BranchesModel> fromJsonList(Map<String, dynamic> response) {
    final List<dynamic> dataList = response['data'] as List<dynamic>;
    return dataList
        .map((item) => BranchesModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
