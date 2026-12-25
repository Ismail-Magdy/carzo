import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// "No Internet Connection" page (Six.pdf).
class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: .symmetric(horizontal: 30.w),
            child: Column(
              mainAxisSize: .min,
              children: [
                SvgPicture.asset(
                  "assets/images/photos/no_internet.svg",
                  width: 260.w,
                ),
                verticalSpace(30),
                Text(
                  "No Internet Connection",
                  textAlign: .center,
                  style: AppFonts.font18DarkSemiBold,
                ),
                verticalSpace(10),
                Text(
                  "Please check your network settings and try again.",
                  textAlign: .center,
                  style: AppFonts.font14GreyRegular.copyWith(
                    color: AppColors.drawerColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
