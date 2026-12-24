import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// Sell hub card: car photo on the left, label on the right (Five.pdf).
class SellOptionCard extends StatelessWidget {
  const SellOptionCard({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.onTap,
  });

  final String title;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      borderRadius: .circular(10.r),
      child: InkWell(
        borderRadius: .circular(10.r),
        onTap: onTap,
        child: SizedBox(
          height: 95.h,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: .all(8.r),
                  child: Image.asset(imageAsset, fit: .contain),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  title,
                  textAlign: .center,
                  style: AppFonts.font16DarkSemiBold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
