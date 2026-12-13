import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/product/presentation/cubit/compare/compare_selection_cubit.dart';
import 'package:bond/features/product/presentation/cubit/details/product_details_cubit.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_header_section.dart';
import 'package:bond/features/product/presentation/widgets/product_details/similar_products_section.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_image_gallery.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_info_section.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_price_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'cart_button_design.dart';

class ProductDetailsBody extends StatelessWidget {
  final ProductModel productModel;

  const ProductDetailsBody({super.key, required this.productModel});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsCubit, BaseState<CartItem>>(
      builder: (context, state) {
        final cubit = context.read<ProductDetailsCubit>();
        final product = cubit.catalogProduct ?? productModel;
        return Scaffold(
          body: Column(
            children: [
              if (state.identifier == 'product_details' && state.isLoading)
                const LinearProgressIndicator(minHeight: 2),
              if (state.identifier == 'product_details' && state.isFailure)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText(
                          text:
                              state.error?.toString() ??
                              context.localizations.somethingWentWrong,
                          maxLines: 3,
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).refreshIndicatorSemanticLabel,
                        onPressed: () => cubit.getProductDetails(
                          id: productModel.id ?? 0,
                          forceRefresh: true,
                        ),
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: ProductImageGallery(
                        images: [
                          if (product.featureImage != null)
                            product.featureImage!,
                          ...?product.images,
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          SizedBox(height: 16.h),
                          ProductHeaderSection(product: product),
                          SizedBox(height: 20.h),
                          ProductPriceSection(product: product),
                          SizedBox(height: 24.h),
                          ProductInfoSection(product: product),
                        ]),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SimilarProductsSection(productId: product.id ?? 0),
                    ),
                    SliverToBoxAdapter(
                      child: Builder(
                        builder: (context) {
                          final selection = lookupCompareSelection(context);
                          if (selection == null) {
                            return SizedBox(height: 40.h);
                          }
                          return BlocBuilder<
                            CompareSelectionCubit,
                            CompareSelectionState
                          >(
                            bloc: selection,
                            builder: (context, state) {
                              return SizedBox(
                                height: state.products.isEmpty ? 40.h : 128.h,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: CartButtonDesign(productModel: product),
        );
      },
    );
  }
}
