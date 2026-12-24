import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/seller_avatar.dart';
import '../../data/models/showroom_model.dart';

/// White card: ringed logo on the left, centered name (Three.pdf).
class ShowroomListItem extends StatelessWidget {
  const ShowroomListItem({
    super.key,
    required this.showroom,
    required this.onTap,
  });

  final ShowroomModel showroom;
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
                name: showroom.name,
                logoUrl: showroom.logo,
                size: 75,
                borderColor: AppColors.primaryColor,
              ),
              horizontalSpace(12),
              Expanded(
                child: Text(
                  showroom.name ?? "Unknown",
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
