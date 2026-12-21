import 'package:bond/features/main/presentation/widget/home/banner/banner_navigation.dart';

import 'notification_payload.dart';

enum NotificationDestinationKind {
  banner,
  order,
  orderLists,
  insuranceOrder,
  prescriptionOrder,
  ticket,
}

class NotificationDestination {
  const NotificationDestination._(this.kind, {this.id, this.link, this.status});

  final NotificationDestinationKind kind;
  final int? id;
  final BannerLink? link;
  final String? status;

  bool get requiresLogin => kind != NotificationDestinationKind.banner;

  Object get key => (kind, id, link?.kind, link?.uri);

  static NotificationDestination? resolve(
    Map<dynamic, dynamic> data, {
    bool fromDatabase = false,
  }) {
    final event = notificationText(data['type'])?.toLowerCase();
    if (!fromDatabase &&
        (event == 'insurance_order_status_changed' ||
            event == 'prescription_order_status_changed')) {
      final id = notificationResourceId(data['order_id']);
      if (id == null) return null;
      return NotificationDestination._(
        event == 'insurance_order_status_changed'
            ? NotificationDestinationKind.insuranceOrder
            : NotificationDestinationKind.prescriptionOrder,
        id: id,
        status: notificationText(data['new_status']),
      );
    }

    final path = _parsePath(notificationText(data['redirect_path']));
    final explicitType = notificationText(data['redirect_type'])?.toLowerCase();
    final ticketEvent =
        event == 'ticket_replied' || event == 'ticket_status_changed';
    final type = explicitType ?? (ticketEvent ? 'ticket' : path?.type);
    final id =
        notificationResourceId(data['redirect_id']) ??
        (type == 'ticket' ? notificationResourceId(data['ticket_id']) : null) ??
        (path?.type == type ? path?.id : null);

    if (type == 'order' && id != null) {
      // The list API flattens all three order families to orders/{id}.
      return fromDatabase
          ? const NotificationDestination._(
              NotificationDestinationKind.orderLists,
            )
          : NotificationDestination._(
              NotificationDestinationKind.order,
              id: id,
            );
    }
    if (type == 'ticket' && id != null) {
      return NotificationDestination._(
        NotificationDestinationKind.ticket,
        id: id,
      );
    }
    if (type == null) return null;

    final link = BannerLink.fromRedirect(
      type: type,
      id: id,
      url: notificationText(data['redirect_url']),
    );
    return link == null
        ? null
        : NotificationDestination._(
            NotificationDestinationKind.banner,
            id: link.id,
            link: link,
          );
  }

  static ({String type, int? id})? _parsePath(String? path) {
    if (path == null) return null;
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    if (normalized == 'offers') return (type: 'offers', id: null);
    if (normalized == 'products') return (type: 'product_list', id: null);

    final segments = normalized.split('/');
    if (segments.length != 2 || !RegExp(r'^\d+$').hasMatch(segments.last)) {
      return null;
    }
    final id = notificationResourceId(segments.last);
    final type = switch (segments.first) {
      'products' => 'product',
      'categories' => 'category',
      'brands' => 'brand',
      'orders' => 'order',
      'tickets' => 'ticket',
      _ => null,
    };
    return type == null || id == null ? null : (type: type, id: id);
  }
}
