import 'package:bond/core/services/api/dio_consumer.dart';
import 'package:bond/core/services/api/end_points.dart';
import 'package:bond/core/services/api/status_code.dart';
import 'package:bond/core/services/network/error/exceptions.dart';
import 'package:bond/core/services/socket.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RealtimeTokenProvider)
class RealtimeTokenProviderImpl implements RealtimeTokenProvider {
  RealtimeTokenProviderImpl(this._dioConsumer);

  final DioConsumer _dioConsumer;

  @override
  Future<RealtimeConfig> fetchConfig() async {
    try {
      final response = await _dioConsumer
          .post(EndPoints.realtimeToken)
          .factory(_asMap)
          .execute();
      final data = response['data'];
      if (data is! Map) return const RealtimeConfig(enabled: false);
      return RealtimeConfig.fromJson(Map<String, dynamic>.from(data));
    } on ServerException catch (error) {
      if (error.statusCode == StatusCode.unauthorized) {
        throw const RealtimeUnauthorized();
      }
      rethrow;
    }
  }
}

Map<String, dynamic> _asMap(Map<String, dynamic> json) => json;
