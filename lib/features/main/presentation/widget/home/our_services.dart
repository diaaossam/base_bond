import 'package:animate_do/animate_do.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/design/pressable_scale.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../widgets/section_header.dart';

class OurServicesDesign extends StatelessWidget {
  const OurServicesDesign({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: context.localizations.ourServices),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Expanded(
                  child: FadeInUp(
                    duration: const Duration(milliseconds: 400),
                    child: ServiceCard(
                      icon: Assets.icons.insuranceCompany,
                      label: context.localizations.orderWithYourInsurance,
                      onTap: () => context.router
                          .push(PrescriptionRoute(isInsurance: true)),
                      gradientColors: [
                        scheme.primary.withValues(alpha: 0.12),
                        scheme.primaryContainer,
                      ],
                      accent: scheme.primary,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: FadeInUp(
                    duration: const Duration(milliseconds: 400),
                    delay: const Duration(milliseconds: 70),
                    child: ServiceCard(
                      icon: Assets.icons.insuranceProfile,
                      label: context.localizations.prescriptionOrder,
                      onTap: () => context.router
                          .push(PrescriptionRoute(isInsurance: false)),
                      gradientColors: [
                        scheme.secondary.withValues(alpha: 0.2),
                        scheme.secondaryContainer,
                      ],
                      accent: scheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;
  final List<Color> gradientColors;
  final Color accent;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.gradientColors,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 10.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: accent.withValues(alpha: 0.16),
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.1),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: scheme.surfaceContainer.withValues(alpha: 0.92),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AppImage.asset(
                icon,
                size: 16.r,
                color: accent,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: AppText(
                text: label,
                textSize: 9,
                maxLines: 2,
                align: TextAlign.start,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
