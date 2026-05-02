class LoginParams {
  LoginParams({this.phone, this.deviceToken, this.deviceType});

  LoginParams.fromJson(dynamic json) {
    phone = json['phone'];
    deviceToken = json['device_token'];
    deviceType = json['device_type'];
  }

  String? phone;
  String? deviceToken;
  String? deviceType;

  LoginParams copyWith({
    String? phone,
    String? deviceToken,
    String? deviceType,
  }) => LoginParams(
    phone: phone ?? this.phone,
    deviceToken: deviceToken ?? this.deviceToken,
    deviceType: deviceType ?? this.deviceType,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['phone'] = phone;
    map['device_token'] = deviceToken;
    map['device_type'] = deviceType;
    return map;
  }
}
