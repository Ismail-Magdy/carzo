import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../helpers/spacing.dart';
import '../themes/app_fonts.dart';

/// Empty state shown when a car list has no results
/// (Car Brand, Search, New/Used Cars, ...).
class NoCarsAvailable extends StatelessWidget {
  const NoCarsAvailable({
    super.key,
    this.title = "No Cars Available",
    this.message =
        "Sorry, there are no cars currently available. Please check back later.",
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: .symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            // Image
            Image.asset(
              "assets/images/photos/no_cars_available.png",
              height: 200.h,
            ),
            //
            verticalSpace(16),
            // Title
            Text(title, textAlign: .center, style: AppFonts.font18DarkSemiBold),
            //
            verticalSpace(8),
            // Message
            Text(
              message,
              textAlign: .center,
              style: AppFonts.font14GreyRegular,
            ),
            //
          ],
        ),
      ),
    );
  }
}
