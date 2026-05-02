class OtpParams {
  OtpParams({
    this.phone,
    this.otpCode,
    this.deviceToken,
    this.deviceType,
    this.isLogin,
  });

  OtpParams.fromJson(dynamic json) {
    phone = json['phone'];
    otpCode = json['otp_code'];
    deviceToken = json['device_token'];
    deviceType = json['device_type'];
  }

  String? phone;
  String? otpCode;
  String? deviceToken;
  String? deviceType;
  bool? isLogin;

  OtpParams copyWith({
    String? phone,
    String? otpCode,
    String? deviceToken,
    String? deviceType,
    bool? isLogin,
  }) => OtpParams(
    phone: phone ?? this.phone,
    otpCode: otpCode ?? this.otpCode,
    deviceToken: deviceToken ?? this.deviceToken,
    deviceType: deviceType ?? this.deviceType,
    isLogin: isLogin ?? this.isLogin,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['phone'] = phone;
    map['otp_code'] = otpCode;
    map['device_token'] = deviceToken;
    map['device_type'] = deviceType;
    return map;
  }
}
