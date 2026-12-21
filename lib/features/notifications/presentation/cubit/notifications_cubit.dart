import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/services/notification_service/notification_payload.dart';
import 'package:bond/features/notifications/data/models/notification_model.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/bloc/helper/either_extensions.dart';
import '../../data/repositories/notification_repository.dart';

@injectable
class NotificationsCubit extends Cubit<BaseState<List<NotificationModel>>>
    with AsyncHandler<List<NotificationModel>> {
  final NotificationRepositoryImpl notificationRepositoryImpl;

  NotificationsCubit(this.notificationRepositoryImpl) : super(BaseState());

  Future<bool>? _readRequest;
  int _loadGeneration = 0;
  final _confirmedDuringLoad = <String>{};

  Future<void> getAllNotifications() async {
    final generation = ++_loadGeneration;
    _confirmedDuringLoad.clear();
    emit(state.loading(identifier: 'getNotifications'));
    await _markAllAsRead();
    if (isClosed || generation != _loadGeneration) return;
    final result = await notificationRepositoryImpl.getAllNotifications();
    if (isClosed || generation != _loadGeneration) return;
    result.fold(
      (failure) =>
          emit(state.failure(failure.message, identifier: 'getNotifications')),
      (items) => emit(
        state.success(
          identifier: 'getNotifications',
          data: items
              .map(
                (item) => _confirmedDuringLoad.contains(item.id)
                    ? item.asRead()
                    : item,
              )
              .toList(),
        ),
      ),
    );
    _confirmedDuringLoad.clear();
  }

  Future<void> markRead(NotificationModel notification) async {
    if (notification.isRead == true ||
        notificationRecordId(notification.id) == null)
      return;
    final visible = state.data ?? [];
    if (!await _markAllAsRead() || isClosed) return;
    final ids = visible
        .map((notification) => notification.id)
        .whereType<String>()
        .toSet();
    if (state.isLoading) _confirmedDuringLoad.addAll(ids);
    final current = state.data;
    if (current == null) return;
    emit(
      state.copyWith(
        data: current
            .map(
              (item) => ids.contains(item.id) && item.isRead != true
                  ? item.asRead()
                  : item,
            )
            .toList(),
      ),
    );
  }

  // The existing backend operation applies to the whole inbox.
  Future<bool> _markAllAsRead() => _readRequest ??= notificationRepositoryImpl
      .markAllAsRead()
      .then((result) => result.isRight())
      .whenComplete(() => _readRequest = null);

  Future<void> deleteNotification({required String id}) async {
    await handleAsync(
      call: () => notificationRepositoryImpl.deleteNotification(id: id),
      onSuccess: (data) => state.data ?? [],
      identifier: "deleteNotifications",
    );
  }
}
