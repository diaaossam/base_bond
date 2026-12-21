import 'dart:async';

import 'package:bond/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:bond/features/notifications/data/models/notification_model.dart';
import 'package:bond/features/notifications/data/repositories/notification_repository.dart';
import 'package:bond/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads backend boolean and IDs and safely handles malformed fields', () {
    final row = NotificationModel.fromJson({
      'id': _firstId,
      'redirect_id': 15,
      'is_read': false,
      'created_at': 'invalid',
    });
    expect(row.id, _firstId);
    expect(row.redirectId, 15);
    expect(row.isRead, isFalse);
    expect(row.createdAt, isNull);
    expect(row.asRead().toJson()['is_read'], isTrue);
    expect(NotificationModel.fromJson({'redirect_id': ' 23 '}).redirectId, 23);
    expect(NotificationModel.fromJson({'redirect_id': []}).redirectId, isNull);
  });

  test(
    'a read failure during refresh still shows and retains unread rows',
    () async {
      final source = _Source()
        ..read = () async => throw StateError('unavailable');
      final cubit = _cubit(source);
      addTearDown(cubit.close);
      await cubit.getAllNotifications();
      expect(cubit.state.isSuccess, isTrue);
      expect(
        cubit.state.data!.where((item) => item.isRead == false),
        hasLength(2),
      );
      await cubit.markRead(cubit.state.data!.first);
      expect(cubit.state.data!.first.isRead, isFalse);
      expect(source.readCalls, 2);
    },
  );

  test(
    'valid unread taps share one request and sync all rows on success',
    () async {
      final source = _Source()
        ..read = () async => throw StateError('unavailable');
      final cubit = _cubit(source);
      addTearDown(cubit.close);
      await cubit.getAllNotifications();

      final response = Completer<void>();
      source.read = () => response.future;
      final rows = cubit.state.data!;
      final first = cubit.markRead(rows.first);
      final second = cubit.markRead(rows[1]);
      expect(source.readCalls, 2);
      expect(cubit.state.data!.first.isRead, isFalse);
      response.complete();
      await Future.wait([first, second]);

      expect(
        cubit.state.data!.where((item) => item.isRead == true),
        hasLength(2),
      );
      await cubit.markRead(cubit.state.data!.first);
      await cubit.markRead(NotificationModel(id: '../invalid', isRead: false));
      expect(source.readCalls, 2);
    },
  );
}

const _firstId = 'ff6ae705-8723-4d86-8d3f-6c85384f3e03';
const _secondId = 'ff6ae705-8723-4d86-8d3f-6c85384f3e04';

NotificationsCubit _cubit(_Source source) => NotificationsCubit(
  NotificationRepositoryImpl(notificationRemoteDataSource: source),
);

class _Source implements NotificationRemoteDataSource {
  int readCalls = 0;
  Future<void> Function() read = () async {};

  @override
  Future<void> markAllAsRead() {
    readCalls++;
    return read();
  }

  @override
  Future<List<NotificationModel>> getAllNotification() async => [
    NotificationModel(id: _firstId, isRead: false),
    NotificationModel(id: _secondId, isRead: false),
  ];

  @override
  Future<String> deleteNotification({required String id}) async => '';
}
