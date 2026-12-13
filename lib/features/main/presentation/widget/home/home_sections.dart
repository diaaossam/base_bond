import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/main/presentation/cubit/home_sections/home_sections_cubit.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/product_shimmer.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../config/dependencies/injectable_dependencies.dart';
import 'home_section_block.dart';

class HomeSections extends StatelessWidget {
  const HomeSections({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeSectionsCubit(sl<MainRepositoryImpl>())..load(),
      child: BlocProvider(
        create: (_) => sl<WishlistCubit>(),
        child:
            BlocBuilder<HomeSectionsCubit, BaseState<List<HomeSectionModel>>>(
              builder: (context, state) {
                if (state.isLoading || state.isInitial) {
                  return const SliverToBoxAdapter(child: ProductShimmer());
                }
                if (state.isFailure) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: Column(
                        children: [
                          AppText(
                            text: context.localizations.somethingWentWrong,
                            textSize: 12,
                            align: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<HomeSectionsCubit>().load(),
                            child: Text(
                              context.localizations.discoveryTryAgain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final sections = HomeSectionModel.visible(
                  state.data ?? const [],
                );
                if (sections.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }
                return SliverList.builder(
                  itemCount: sections.length,
                  itemBuilder: (context, index) =>
                      HomeSectionBlock(section: sections[index]),
                );
              },
            ),
      ),
    );
  }
}
