/// Query for `GET /tickets/{id}/messages`.
///
/// `after_id` and `before_id` are mutually exclusive.
Map<String, dynamic> ticketMessageQuery({
  int? afterId,
  int? beforeId,
  int limit = 50,
}) {
  if (afterId != null && beforeId != null) {
    throw ArgumentError('after_id and before_id cannot be sent together');
  }
  if (limit < 1 || limit > 50) {
    throw ArgumentError.value(limit, 'limit', 'must be from 1 to 50');
  }
  return {
    'limit': limit,
    if (afterId != null) 'after_id': afterId,
    if (beforeId != null) 'before_id': beforeId,
  };
}
