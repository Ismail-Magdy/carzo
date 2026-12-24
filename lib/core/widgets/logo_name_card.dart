import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../helpers/spacing.dart';
import '../themes/app_colors.dart';
import '../themes/app_fonts.dart';
import 'seller_avatar.dart';

/// White card with a ringed logo on the left and the centered name: Car
/// Showrooms and the Insurance / Maintenance / Rescue lists (Three.pdf).
class LogoNameCard extends StatelessWidget {
  const LogoNameCard({
    super.key,
    required this.name,
    required this.logoUrl,
    required this.onTap,
  });

  final String? name;
  final String? logoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      borderRadius: .circular(10.r),
      child: InkWell(
        borderRadius: .circular(10.r),
        onTap: onTap,
        child: Padding(
          padding: .symmetric(horizontal: 22.w, vertical: 10.h),
          child: Row(
            children: [
              SellerAvatar(
                name: name,
                logoUrl: logoUrl,
                size: 75,
                borderColor: AppColors.primaryColor,
              ),
              horizontalSpace(12),
              Expanded(
                child: Text(
                  name ?? "Unknown",
                  textAlign: .center,
                  maxLines: 2,
                  overflow: .ellipsis,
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
