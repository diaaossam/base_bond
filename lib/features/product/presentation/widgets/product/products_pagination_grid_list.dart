import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_widget.dart';
import 'package:bond/features/product/presentation/widgets/product/product_list_item_widget.dart';
import 'package:bond/widgets/loading/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../../../../core/utils/app_size.dart';
import '../../../data/models/response/product_model.dart';
import 'empty_product_widget.dart';
import 'product_shimmer.dart';

class ProductsPaginationGridList extends StatelessWidget {
  final PagingState<int, ProductModel> paging;
  final VoidCallback fetchNextPage;
  final Function(bool, ProductModel) onFavTapped;
  final bool isGridView;

  const ProductsPaginationGridList({
    super.key,
    required this.paging,
    required this.fetchNextPage,
    required this.onFavTapped,
    required this.isGridView,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: screenPadding(),
      sliver: isGridView
          ? PagedSliverGrid(
              state: paging,
              fetchNextPage: fetchNextPage,
              builderDelegate: PagedChildBuilderDelegate<ProductModel>(
                firstPageErrorIndicatorBuilder: _retry,
                newPageErrorIndicatorBuilder: _retry,
                firstPageProgressIndicatorBuilder: (context) =>
                    const ProductShimmer(),
                itemBuilder: (context, item, index) => _AnimatedItemWrapper(
                  key: ValueKey(('grid', item.id ?? index)),
                  child: ProductItemWidget(
                    onFavTapped: (data) {
                      onFavTapped(data, item);
                    },
                    key: ValueKey(item.id.toString()),
                    product: item,
                    index: index,
                    isLiked: item.isAddedToFavourite ?? false,
                  ),
                ),
                noItemsFoundIndicatorBuilder: (context) =>
                    EmptyProductsWidget(),
                newPageProgressIndicatorBuilder: (context) => LoadingWidget(),
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                mainAxisSpacing: 5.h,
                crossAxisSpacing: 5.h,
              ),
            )
          : PagedSliverList(
              state: paging,
              fetchNextPage: fetchNextPage,
              builderDelegate: PagedChildBuilderDelegate<ProductModel>(
                firstPageErrorIndicatorBuilder: _retry,
                newPageErrorIndicatorBuilder: _retry,
                firstPageProgressIndicatorBuilder: (context) =>
                    const ProductShimmer(),
                itemBuilder: (context, item, index) => _AnimatedItemWrapper(
                  key: ValueKey(('list', item.id ?? index)),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: ProductListItemWidget(
                      onFavTapped: (data) {
                        onFavTapped(data, item);
                      },
                      key: ValueKey(item.id.toString()),
                      product: item,
                      index: index,
                      isLiked: item.isAddedToFavourite ?? false,
                    ),
                  ),
                ),
                noItemsFoundIndicatorBuilder: (context) =>
                    EmptyProductsWidget(),
                newPageProgressIndicatorBuilder: (context) => LoadingWidget(),
              ),
            ),
    );
  }

  Widget _retry(BuildContext context) => Center(
    child: TextButton(
      onPressed: fetchNextPage,
      child: Text(context.localizations.discoveryTryAgain),
    ),
  );
}

class _AnimatedItemWrapper extends StatefulWidget {
  final Widget child;

  const _AnimatedItemWrapper({super.key, required this.child});

  @override
  State<_AnimatedItemWrapper> createState() => _AnimatedItemWrapperState();
}

class _AnimatedItemWrapperState extends State<_AnimatedItemWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}
