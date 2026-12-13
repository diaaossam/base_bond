import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/bloc/helper/either_extensions.dart';
import '../../../data/repositories/product_repository_impl.dart';

@Injectable()
class BrandCubit extends Cubit<BaseState<List<BrandModel>>>
    with AsyncHandler<List<BrandModel>> {
  final ProductRepositoryImpl productRepository;

  BrandCubit(this.productRepository) : super(BaseState.initial());

  Future<void> getBrands({bool? featured, bool? hasProducts}) async {
    await handleAsync(
      identifier: 'brands',
      call: () => productRepository.getBrands(
        featured: featured,
        hasProducts: hasProducts,
      ),
      onSuccess: (data) => data,
    );
  }
}
