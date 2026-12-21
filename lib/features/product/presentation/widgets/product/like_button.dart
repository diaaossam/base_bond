import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:like_button/like_button.dart';

import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../gen/assets.gen.dart';
import '../../../../../widgets/image_picker/app_image.dart';

class LikeButtonDesign extends StatelessWidget {
  final Function(bool) onTapped;
  final bool isLiked;
  final num? productId;
  final double? size;
  final double? padding;
  final bool showBorder;

  const LikeButtonDesign({
    super.key,
    required this.onTapped,
    required this.isLiked,
    this.productId,
    this.size,
    this.padding,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    if (productId == null || !sl.isRegistered<ProductRepositoryImpl>()) {
      return _buildButton(context, isLiked);
    }
    final repository = sl<ProductRepositoryImpl>();
    return ValueListenableBuilder<int>(
      valueListenable: repository.favoriteChanges,
      builder: (context, _, child) => _buildButton(
        context,
        repository.favoriteOverride(productId) ?? isLiked,
      ),
    );
  }

  Widget _buildButton(BuildContext context, bool liked) {
    return LikeButton(
      size: size ?? 35,
      onTap: _onTapped,
      isLiked: liked,
      circleColor: CircleColor(
        start: context.colorScheme.error,
        end: context.colorScheme.error,
      ),
      bubblesColor: BubblesColor(
        dotPrimaryColor: context.colorScheme.error,
        dotSecondaryColor: context.colorScheme.onSurface,
      ),
      likeBuilder: (bool isLiked) {
        return Container(
          padding: EdgeInsets.all(padding ?? 5),
          decoration: BoxDecoration(
            border: showBorder
                ? Border.all(color: context.colorScheme.outline)
                : null,
            shape: BoxShape.circle,
            color: context.colorScheme.surfaceContainer,
          ),
          child: AppImage.asset(
            isLiked ? Assets.icons.heart2 : Assets.icons.heart,
          ),
        );
      },
    );
  }

  Future<bool?> _onTapped(bool isLiked) async {
    onTapped(!isLiked);
    return ApiConfig.isGuest == true ? isLiked : !isLiked;
  }
}
