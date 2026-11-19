import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/bloc/helper/base_state.dart';
import '../../../../../core/enum/deleivery_method.dart';
import '../../../../../core/services/network/error/failures.dart';
import '../../../../../core/utils/api_config.dart';
import '../../../data/models/response/order_quote_model.dart';
import '../../../data/repositories/order_repository_impl.dart';
import '../cart/cart_cubit.dart';
import '../cart/cart_state_data.dart';
import 'quote_state_data.dart';

@injectable
class QuoteCubit extends Cubit<BaseState<QuoteStateData>> {
  final OrderRepositoryImpl orderRepository;
  QuoteCubit(this.orderRepository)
    : super(BaseState.initial(data: const QuoteStateData()));

  CartCubit? _cart;
  StreamSubscription<BaseState<CartStateData>>? _cartSubscription;
  Timer? _debounce;
  Timer? _spacing;
  Timer? _cooldown;
  QuoteInput? _input;
  OrderQuoteModel? _quote;
  String? _quoteIdentity;
  (String?, bool?)? _session;
  (String?, bool?)? _rejectedSession;
  int _sessionRevision = 0;
  int _revision = 0;
  bool _inFlight = false;
  bool _pending = false;
  bool _debounced = false;
  bool _active = true;
  bool _waitingForCart = false;
  int? _pricedCartRevision;
  bool get isCurrent {
    if (isClosed ||
        !state.data!.isCurrent ||
        !_active ||
        _inFlight ||
        _pending ||
        _waitingForCart ||
        !_authenticated ||
        _session != _currentSession ||
        _pricedCartRevision != _cart?.purchasingRevision ||
        _input?.language != (ApiConfig.language?.name == 'en' ? 'en' : 'ar')) {
      return false;
    }
    try {
      return _input ==
          QuoteInput.fromCart(
            _cart!.state.data!,
            sessionRevision: _sessionRevision,
            language: _input!.language,
            addressId: _addressId,
            deliveryMethod: _delivery,
          );
    } catch (_) {
      return false;
    }
  }

  bool _automaticRateRetryUsed = false;
  DateTime? _retryAt;
  num? _addressId;
  DeliveryMethod _delivery = DeliveryMethod.home_delivery;

  (String?, bool?) get _currentSession =>
      (ApiConfig.userToken, ApiConfig.isGuest);
  bool get _authenticated =>
      ApiConfig.isGuest == false && ApiConfig.userToken?.isNotEmpty == true;

  void bind(CartCubit cart) {
    if (_cart != null) throw StateError('QuoteCubit is already bound');
    _cart = cart;
    _cartSubscription = cart.stream.listen((_) => _sync());
    ApiConfig.changes.addListener(_sync);
    _sync();
  }

  void setContext({
    num? addressId,
    DeliveryMethod deliveryMethod = DeliveryMethod.home_delivery,
  }) {
    _addressId = addressId;
    _delivery = deliveryMethod;
    _sync();
  }

  void _sync() {
    if (isClosed || _cart == null) return;
    final session = _currentSession;
    if (_session != session) {
      _session = session;
      _sessionRevision++;
      _revision++;
      _rejectedSession = null;
      _input = null;
      _quote = null;
      _quoteIdentity = null;
      _pending = false;
      _cooldown?.cancel();
      _cooldown = null;
      _retryAt = null;
      _automaticRateRetryUsed = false;
    }
    if (!_authenticated) {
      _reset(QuotePhase.guest);
      return;
    }
    if (!_cart!.bundleSelectionsLoaded) {
      _reset(QuotePhase.initial);
      return;
    }
    if (_cart!.isEmpty) {
      _reset(QuotePhase.empty);
      return;
    }
    if (_delivery != DeliveryMethod.home_delivery) {
      _reset(QuotePhase.unsupported);
      return;
    }
    QuoteInput input;
    try {
      input = QuoteInput.fromCart(
        _cart!.state.data!,
        sessionRevision: _sessionRevision,
        language: ApiConfig.language?.name == 'en' ? 'en' : 'ar',
        addressId: _addressId,
        deliveryMethod: _delivery,
      );
    } catch (_) {
      _reset(
        QuotePhase.failure,
        failure: const ServerFailure(
          error: 'Invalid quote selections',
          code: 0,
        ),
      );
      return;
    }
    if (_cart!.state.isLoading && _cart!.state.identifier == 'request') {
      _waitingForCart = true;
      _input = input;
      _revision++;
      _pending = false;
      _debounce?.cancel();
      _emit(QuotePhase.stale);
      return;
    }
    final waiting = _waitingForCart;
    _waitingForCart = false;
    if (_input == input && !waiting) return;
    if (waiting && input.identity == _quoteIdentity && _quote != null) {
      _pricedCartRevision = _cart!.purchasingRevision;
      _emit(QuotePhase.ready);
      return;
    }
    _input = input;
    _revision++;
    _pending = true;
    _debounced = false;
    _automaticRateRetryUsed = false;
    _debounce?.cancel();
    if (_rejectedSession == session) {
      _pending = false;
      _emit(
        QuotePhase.failure,
        failure: const ServerFailure(error: 'Unauthenticated', code: 401),
      );
      return;
    }
    _emit(
      !_active
          ? QuotePhase.stale
          : _cooldown != null
          ? QuotePhase.rateLimited
          : QuotePhase.debouncing,
    );
    if (_active) _schedule();
  }

  void _reset(QuotePhase phase, {Failure? failure}) {
    _debounce?.cancel();
    _input = null;
    _quote = null;
    _quoteIdentity = null;
    _pending = false;
    _debounced = false;
    _waitingForCart = false;
    _pricedCartRevision = null;
    _revision++;
    _emit(phase, failure: failure);
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _debounced = true;
      _pump();
    });
  }

  bool isBoundTo(CartCubit cart) => identical(_cart, cart);

  void invalidate() {
    _revision++;
    _debounce?.cancel();
    _pending = false;
    _debounced = false;
    _emit(QuotePhase.stale);
  }

  void retry() {
    _sync();
    if (isClosed ||
        !_active ||
        !_authenticated ||
        _input == null ||
        _cooldown != null ||
        _rejectedSession == _currentSession) {
      return;
    }
    _revision++;
    _pending = true;
    _debounced = true;
    _automaticRateRetryUsed = false;
    _emit(_quote == null ? QuotePhase.loading : QuotePhase.refreshing);
    _pump();
  }

  void setActive(bool active) {
    if (isClosed || _active == active) return;
    _active = active;
    if (!active) {
      _revision++;
      _debounce?.cancel();
      _debounced = false;
      if (_input != null) {
        _pending = true;
        _emit(QuotePhase.stale);
      }
    } else {
      _sync();
      if (_input != null && _rejectedSession != _currentSession) {
        _revision++;
        _pending = true;
        _debounced = false;
        _emit(
          _cooldown == null ? QuotePhase.debouncing : QuotePhase.rateLimited,
        );
        _schedule();
      }
    }
  }

  void _pump() {
    if (isClosed ||
        !_active ||
        !_pending ||
        !_debounced ||
        _input == null ||
        _inFlight ||
        _spacing != null ||
        _cooldown != null) {
      return;
    }
    if (_session != _currentSession || !_authenticated) {
      _sync();
      return;
    }
    if (_rejectedSession == _currentSession) return;
    final input = _input!;
    final revision = _revision;
    final session = _session;
    final purchasingRevision = _cart!.purchasingRevision;
    _pending = false;
    _inFlight = true;
    // One-second spacing also bounds quote traffic to at most 60 starts/minute.
    _spacing = Timer(const Duration(seconds: 1), () {
      _spacing = null;
      _pump();
    });
    _emit(_quote == null ? QuotePhase.loading : QuotePhase.refreshing);
    _request(input, revision, session, purchasingRevision);
  }

  Future<void> _request(
    QuoteInput input,
    int revision,
    (String?, bool?)? session,
    int purchasingRevision,
  ) async {
    try {
      final result = await orderRepository.getOrderQuote(params: input.params);
      if (isClosed) return;
      if (session != _currentSession) {
        _sync();
        return;
      }
      final current =
          revision == _revision &&
          input == _input &&
          _active &&
          purchasingRevision == _cart!.purchasingRevision;
      result.fold(
        (failure) {
          if (failure.statusCode == 429) {
            _rateLimited(failure, current: current);
          } else if (current) {
            if (failure.statusCode == 401) {
              _rejectedSession = session;
              _quote = null;
              _quoteIdentity = null;
            }
            _emit(QuotePhase.failure, failure: failure);
          }
        },
        (quote) {
          if (!current) return;
          _quote = quote;
          _pricedCartRevision = purchasingRevision;
          _quoteIdentity = input.identity;
          _automaticRateRetryUsed = false;
          _emit(QuotePhase.ready);
        },
      );
    } finally {
      _inFlight = false;
      if (!isClosed) _pump();
    }
  }

  void _rateLimited(Failure failure, {required bool current}) {
    final supplied = failure.retryAfter;
    final delay = supplied != null && supplied > Duration.zero
        ? supplied
        : const Duration(seconds: 60);
    _retryAt = DateTime.now().add(delay);
    _cooldown?.cancel();
    _pending = true;
    if (_input != null && _active) {
      _emit(QuotePhase.rateLimited, failure: current ? failure : null);
    }
    final revision = _revision;
    _cooldown = Timer(delay, () {
      _cooldown = null;
      _retryAt = null;
      if (isClosed || _input == null || !_active) return;
      if (_automaticRateRetryUsed) {
        _pending = false;
        _emit(
          QuotePhase.failure,
          failure: current && revision == _revision ? failure : null,
        );
      } else {
        _automaticRateRetryUsed = true;
        _debounced = true;
        _pump();
      }
    });
  }

  void _emit(QuotePhase phase, {Failure? failure}) {
    if (isClosed) return;
    emit(
      BaseState(
        status: phase == QuotePhase.failure
            ? BaseStatus.failure
            : [
                QuotePhase.loading,
                QuotePhase.refreshing,
                QuotePhase.debouncing,
              ].contains(phase)
            ? BaseStatus.loading
            : BaseStatus.success,
        error: failure,
        data: QuoteStateData(
          phase: phase,
          input: _input,
          quote: _quote,
          quoteIdentity: _quoteIdentity,
          revision: _revision,
          failure: failure,
          retryAt: _retryAt,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _spacing?.cancel();
    _cooldown?.cancel();
    ApiConfig.changes.removeListener(_sync);
    _cartSubscription?.cancel();
    return super.close();
  }
}
