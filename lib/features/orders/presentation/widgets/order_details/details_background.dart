import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/color_extensions.dart';

class OrderDetailsBackground extends StatelessWidget {
  const OrderDetailsBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(
              context.colorScheme.primary,
              const Color(0xFF170A32),
              .3,
            )!,
            const Color(0xFF170A32),
          ],
        ),
      ),
    );
  }
}
