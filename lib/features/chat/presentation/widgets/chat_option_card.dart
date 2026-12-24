import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// Chat tab card: picture on the left, title (Four.pdf).
class ChatOptionCard extends StatelessWidget {
  const ChatOptionCard({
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
        child: Padding(
          padding: .symmetric(horizontal: 20.w, vertical: 12.h),
          child: Row(
            children: [
              Image.asset(imageAsset, width: 60.r, height: 60.r),
              horizontalSpace(20),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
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
