import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// Full-width white button: icon on the left, centered label (Three.pdf).
class CompanyContactButton extends StatelessWidget {
  const CompanyContactButton({
    super.key,
    required this.label,
    required this.iconAsset,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(10.r),
        side: const BorderSide(color: AppColors.greyColor),
      ),
      child: InkWell(
        borderRadius: .circular(10.r),
        onTap: onTap,
        child: SizedBox(
          height: 52.h,
          child: Row(
            children: [
              Padding(
                padding: .symmetric(horizontal: 20.w),
                child: SvgPicture.asset(
                  iconAsset,
                  width: 24.r,
                  height: 24.r,
                  colorFilter: const .mode(AppColors.primaryColor, .srcIn),
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: .center,
                  style: AppFonts.font18DarkSemiBold,
                ),
              ),
              // Balances the icon so the label is centered in the button.
              SizedBox(width: 64.w),
            ],
          ),
        ),
      ),
    );
  }
}
