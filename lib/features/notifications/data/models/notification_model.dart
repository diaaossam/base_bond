import 'package:bond/core/services/notification_service/notification_payload.dart';

class NotificationModel {
  NotificationModel({
    this.id,
    this.title,
    this.description,
    this.redirectType,
    this.redirectId,
    this.redirectUrl,
    this.redirectPath,
    this.isRead,
    this.readAt,
    this.readAtForHumans,
    this.createdAt,
    this.createdAtForHumans,
  });

  factory NotificationModel.fromJson(Object? json) {
    final data = json is Map ? json : const {};
    return NotificationModel(
      id: notificationText(data['id']),
      title: notificationText(data['title']),
      description: notificationText(data['description']),
      redirectType: notificationText(data['redirect_type']),
      redirectId: notificationResourceId(data['redirect_id']),
      redirectUrl: notificationText(data['redirect_url']),
      redirectPath: notificationText(data['redirect_path']),
      isRead: switch (data['is_read']) {
        true || 1 || 'true' || '1' => true,
        false || 0 || 'false' || '0' => false,
        _ => null,
      },
      readAt: notificationText(data['read_at']),
      readAtForHumans: notificationText(data['read_at_for_humans']),
      createdAt: DateTime.tryParse(notificationText(data['created_at']) ?? ''),
      createdAtForHumans: notificationText(data['created_at_for_humans']),
    );
  }

  final String? id;
  final String? title;
  final String? description;
  final String? redirectType;
  final int? redirectId;
  final String? redirectUrl;
  final String? redirectPath;
  final bool? isRead;
  final String? readAt;
  final String? readAtForHumans;
  final DateTime? createdAt;
  final String? createdAtForHumans;

  NotificationModel asRead() => NotificationModel(
    id: id,
    title: title,
    description: description,
    redirectType: redirectType,
    redirectId: redirectId,
    redirectUrl: redirectUrl,
    redirectPath: redirectPath,
    isRead: true,
    readAt: readAt,
    readAtForHumans: readAtForHumans,
    createdAt: createdAt,
    createdAtForHumans: createdAtForHumans,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'redirect_type': redirectType,
    'redirect_id': redirectId,
    'redirect_url': redirectUrl,
    'redirect_path': redirectPath,
    'is_read': isRead,
    'read_at': readAt,
    'read_at_for_humans': readAtForHumans,
    'created_at': createdAt?.toIso8601String(),
    'created_at_for_humans': createdAtForHumans,
  };
}
