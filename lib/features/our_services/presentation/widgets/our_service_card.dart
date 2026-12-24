import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// White card: bold label on the left, service picture on the right
/// (Two.pdf).
class OurServiceCard extends StatelessWidget {
  const OurServiceCard({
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
          height: 90.h,
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: .only(left: 20.w),
                  child: Text(title, style: AppFonts.font16DarkSemiBold),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: .all(8.r),
                  child: Image.asset(imageAsset, fit: .contain),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
