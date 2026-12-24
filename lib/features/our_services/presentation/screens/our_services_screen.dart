import 'package:carzo/core/helpers/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../data/models/our_service.dart';
import '../widgets/our_service_card.dart';

/// Our Services (Two.pdf): one card per service, each opening its screen.
class OurServicesScreen extends StatelessWidget {
  const OurServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Our Services"),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: .symmetric(horizontal: 18.w, vertical: 16.h),
                itemCount: OurService.all.length,
                separatorBuilder: (_, _) => verticalSpace(14),
                itemBuilder: (context, index) {
                  final service = OurService.all[index];
                  return OurServiceCard(
                    title: service.title,
                    imageAsset: service.imageAsset,
                    onTap: () => context.pushNamed(
                      service.route,
                      arguments: service.arguments,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
