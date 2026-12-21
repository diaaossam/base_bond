import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/product/presentation/cubit/product_cubit.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/filter/product_filter_bottom_sheet.dart';
import 'package:bond/features/product/presentation/widgets/product/products_pagination_grid_list.dart';
import 'package:bond/widgets/app_bar/custom_sliver_app_bar.dart';
import 'package:bond/widgets/main_widget/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../gen/assets.gen.dart';
import '../../../../../widgets/image_picker/app_image.dart';
import '../../../data/models/request/product_params.dart';

class AllProductBody extends StatefulWidget {
  final ProductParams initialParams;
  final bool fromHome;
  const AllProductBody({
    super.key,
    required this.initialParams,
    required this.fromHome,
  });

  @override
  State<AllProductBody> createState() => _AllProductBodyState();
}

class _AllProductBodyState extends State<AllProductBody> {
  late final TextEditingController _searchController;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final params = context.select((ProductCubit cubit) => cubit.state.params);
    final hasFilters =
        params.copyWith(search: null) !=
        ProductParams(perPage: params.perPage, ids: params.ids);
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        CustomSliverAppBar(
          showLeading: false,
          titleWidget: CustomTextFormField(
            hintText: context.localizations.searchHint,
            controller: _searchController,
            onChanged: (value) => cubit.search(value ?? ''),
            suffixIcon: params.search == null
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).deleteButtonTooltip,
                    onPressed: () {
                      _searchController.clear();
                      cubit.search('');
                    },
                    icon: const Icon(Icons.close),
                  ),
            prefixIcon: AppImage.asset(Assets.icons.searchNormal),
          ),
          actions: [
            InkWell(
              onTap: () => ProductFilterBottomSheet.show(
                context,
                initialParams: params,
                navigationParams: widget.initialParams,
                onApplyFilter: cubit.applyFilters,
              ),
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colorScheme.surfaceContainer,
                ),
                child: Badge(
                  isLabelVisible: hasFilters,
                  child: AppImage.asset(
                    Assets.icons.filter,
                    color: context.colorScheme.shadow,
                  ),
                ),
              ),
            ),
            20.horizontalSpace,
          ],
        ),
      ],
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: 10.h)),
          BlocBuilder<ProductCubit, ProductState>(
            buildWhen: (previous, current) => previous.paging != current.paging,
            builder: (context, state) => BlocBuilder<WishlistCubit, BaseState>(
              builder: (context, _) => ProductsPaginationGridList(
                paging: state.paging,
                fetchNextPage: cubit.loadNextPage,
                isGridView: true,
                onFavTapped: (data, item) {
                  if (ApiConfig.isGuest == true) {
                    SettingsHelper().showGuestDialog(context);
                    return;
                  }
                  item.isAddedToFavourite = data;
                  context.read<WishlistCubit>().toggleWishList(
                    productId: item.id ?? 0,
                    liked: data,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.initialParams.search,
    );
    context.read<ProductCubit>().initialize(widget.initialParams);
  }

  @override
  void didUpdateWidget(covariant AllProductBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialParams != oldWidget.initialParams) {
      _searchController.text = widget.initialParams.search ?? '';
      context.read<ProductCubit>().initialize(widget.initialParams);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
