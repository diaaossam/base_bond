import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:equatable/equatable.dart';

/// Maximum number of products displayed per horizontal section on Home.
const int homeProductSectionMaxItems = 6;

/// Supported curated horizontal product sections on the Home screen.
enum HomeProductSectionType {
  featured(bannerPosition: BannerPosition.afterFeatured),
  newArrivals(bannerPosition: BannerPosition.afterNewArrival),
  bestSellers(bannerPosition: BannerPosition.afterBestSeller);

  const HomeProductSectionType({required this.bannerPosition});

  final BannerPosition bannerPosition;

  ProductParams get params => ProductParams(
    isFeatured: this == featured,
    isNewArrival: this == newArrivals,
    isBestSeller: this == bestSellers,
  );

  ProductParams get previewParams =>
      params.copyWith(perPage: homeProductSectionMaxItems);
}

class HomeProductSectionSlice extends Equatable {
  const HomeProductSectionSlice({
    this.status = BaseStatus.initial,
    this.products = const [],
    this.error,
  });

  final BaseStatus status;
  final List<ProductModel> products;
  final String? error;

  bool get isLoading =>
      status == BaseStatus.initial || status == BaseStatus.loading;

  bool get isVisible => status == BaseStatus.success && products.isNotEmpty;

  bool get isEmpty => status == BaseStatus.success && products.isEmpty;

  bool get isFailure => status == BaseStatus.failure;

  /// Whether this section's dynamic banner slot should remain assigned to the
  /// section rather than falling back to `home_bottom`.
  ///
  /// While loading we reserve the slot so banners don't flash at `home_bottom`
  /// before the section finishes; if empty or unavailable, banners fall back
  /// to `home_bottom` cleanly without duplication.
  bool get reservesBannerSlot => isVisible || isLoading;

  HomeProductSectionSlice copyWith({
    BaseStatus? status,
    List<ProductModel>? products,
    String? error,
    bool clearError = false,
  }) {
    return HomeProductSectionSlice(
      status: status ?? this.status,
      products: products ?? this.products,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [status, products, error];
}

class HomeProductSectionsState extends Equatable {
  const HomeProductSectionsState({
    this.featured = const HomeProductSectionSlice(),
    this.newArrivals = const HomeProductSectionSlice(),
    this.bestSellers = const HomeProductSectionSlice(),
  });

  final HomeProductSectionSlice featured;
  final HomeProductSectionSlice newArrivals;
  final HomeProductSectionSlice bestSellers;

  HomeProductSectionSlice sliceFor(HomeProductSectionType type) {
    return switch (type) {
      HomeProductSectionType.featured => featured,
      HomeProductSectionType.newArrivals => newArrivals,
      HomeProductSectionType.bestSellers => bestSellers,
    };
  }

  /// Active Home banner slots accounting for each product section's live
  /// availability. Empty or failed sections are excluded so their banners
  /// automatically route to [BannerPosition.homeBottom] without duplication.
  Set<BannerPosition> get mountedHomeBannerSlots {
    final slots = Set<BannerPosition>.of(activeHomeBannerSlots);
    for (final type in HomeProductSectionType.values) {
      if (!sliceFor(type).reservesBannerSlot) {
        slots.remove(type.bannerPosition);
      }
    }
    return slots;
  }

  HomeProductSectionsState copyWithSlice(
    HomeProductSectionType type,
    HomeProductSectionSlice slice,
  ) {
    return switch (type) {
      HomeProductSectionType.featured => HomeProductSectionsState(
        featured: slice,
        newArrivals: newArrivals,
        bestSellers: bestSellers,
      ),
      HomeProductSectionType.newArrivals => HomeProductSectionsState(
        featured: featured,
        newArrivals: slice,
        bestSellers: bestSellers,
      ),
      HomeProductSectionType.bestSellers => HomeProductSectionsState(
        featured: featured,
        newArrivals: newArrivals,
        bestSellers: slice,
      ),
    };
  }

  @override
  List<Object?> get props => [featured, newArrivals, bestSellers];
}

/// Manages the three independent Home horizontal product sections
/// (Featured Products, New Arrivals, Best Sellers).
///
/// - Fetches sections concurrently with independent states.
/// - Prevents duplicate in-flight requests and ignores stale responses.
/// - Caps displayed Home products to [homeProductSectionMaxItems] (6).
class HomeProductSectionsCubit extends Cubit<HomeProductSectionsState> {
  HomeProductSectionsCubit(this.productRepository)
    : super(const HomeProductSectionsState());

  final ProductRepositoryImpl productRepository;

  final Map<HomeProductSectionType, int> _requestSequence = {};
  final Map<HomeProductSectionType, Future<void>> _inFlight = {};

  Future<void> loadAll({bool forceRefresh = false}) {
    return Future.wait([
      for (final type in HomeProductSectionType.values)
        loadSection(type, forceRefresh: forceRefresh),
    ]);
  }

  Future<void> loadSection(
    HomeProductSectionType type, {
    bool forceRefresh = false,
  }) {
    final pending = _inFlight[type];
    if (pending != null) return pending;
    if (isClosed) return Future.value();
    if (!forceRefresh && state.sliceFor(type).status == BaseStatus.success) {
      return Future.value();
    }

    final seq = (_requestSequence[type] ?? 0) + 1;
    _requestSequence[type] = seq;

    final future = _fetchSection(type, seq);
    _inFlight[type] = future;
    return future;
  }

  Future<void> _fetchSection(HomeProductSectionType type, int seq) async {
    final currentSlice = state.sliceFor(type);
    if (!isClosed && currentSlice.products.isEmpty) {
      emit(
        state.copyWithSlice(
          type,
          currentSlice.copyWith(status: BaseStatus.loading, clearError: true),
        ),
      );
    }

    try {
      final response = await productRepository.getProducts(type.previewParams);
      if (isClosed || seq != _requestSequence[type]) return;

      response.fold(
        (failure) {
          final latest = state.sliceFor(type);
          emit(
            state.copyWithSlice(
              type,
              latest.copyWith(
                status: BaseStatus.failure,
                error: failure.message,
              ),
            ),
          );
        },
        (products) {
          final capped = products
              .take(homeProductSectionMaxItems)
              .toList(growable: false);
          emit(
            state.copyWithSlice(
              type,
              HomeProductSectionSlice(
                status: BaseStatus.success,
                products: capped,
              ),
            ),
          );
        },
      );
    } finally {
      if (seq == _requestSequence[type]) {
        _inFlight.remove(type);
      }
    }
  }
}
