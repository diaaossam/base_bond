import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/bloc/helper/either_extensions.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:injectable/injectable.dart';

@injectable
class OrderDetailsCubit extends Cubit<BaseState<String>>
    with AsyncHandler<String> {
  static const detailsRequest = 'order_details';

  final OrderRepositoryImpl _orderRepository;

  // Track rated products for this order
  final Set<int> _ratedProductIds = {};
  Orders? _order;
  bool _refreshed = false;
  int? _loadedId;
  int? _requestedId;
  int _generation = 0;
  Future<void>? _pending;

  OrderDetailsCubit(this._orderRepository) : super(BaseState());

  Orders? get order => _order;
  bool get refreshed => _refreshed;

  bool isProductRated(int productId) => _ratedProductIds.contains(productId);

  /// Shows [incoming] immediately, then loads the latest details for its id.
  Future<void> open(Orders incoming) {
    final id = incoming.id?.toInt() ?? 0;
    final switched = _order?.id != incoming.id;
    if (_order == null || switched) {
      _order = incoming;
      _refreshed = false;
      _loadedId = null;
    }
    return load(id: id, force: switched);
  }

  Future<void> load({required int id, bool force = false}) {
    if (id <= 0) return Future.value();
    if (!force && _pending != null && _requestedId == id) return _pending!;
    if (!force && _refreshed && _loadedId == id) return Future.value();
    _requestedId = id;
    final generation = ++_generation;
    emit(BaseState.loading(data: state.data, identifier: detailsRequest));
    final future = _fetch(id, generation);
    _pending = future;
    return future;
  }

  Future<void> _fetch(int id, int generation) async {
    try {
      final result = await _orderRepository.getOrderDetails(id: id);
      if (isClosed || generation != _generation) return;
      result.fold(
        (failure) => emit(
          BaseState.failure(
            data: state.data,
            error: failure.message,
            identifier: detailsRequest,
          ),
        ),
        (order) {
          _order = order;
          _refreshed = true;
          _loadedId = id;
          emit(BaseState.success(data: state.data, identifier: detailsRequest));
        },
      );
    } finally {
      if (generation == _generation) _pending = null;
    }
  }

  Future<void> cancelOrder({required num id}) async {
    final message = await handleAsync(
      call: () => _orderRepository.deleteOrder(id: id),
      onSuccess: (data) => data,
    );
    if (message != null) await load(id: id.toInt(), force: true);
  }

  Future<void> rateProduct({
    required int productId,
    required int orderId,
    required int rating,
    String? comment,
  }) async {
    await handleAsync(
      identifier: 'rate_product_$productId',
      call: () => _orderRepository.rateOrderItem(
        productId: productId,
        orderId: orderId,
        rating: rating,
        comment: comment,
      ),
      onSuccess: (data) {
        _ratedProductIds.add(productId);
        return 'success';
      },
    );
  }
}
