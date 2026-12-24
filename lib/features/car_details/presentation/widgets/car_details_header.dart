import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../data/models/car_details_model.dart';

/// Car name, description, availability and the New/Used chip.
class CarDetailsHeader extends StatelessWidget {
  const CarDetailsHeader({super.key, required this.car});

  final CarDetailsModel car;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .start,
      children: [
        // Name & Description
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                car.carName ?? "Unknown Car",
                maxLines: 2,
                overflow: .ellipsis,
                style: AppFonts.font16DarkSemiBold,
              ),
              verticalSpace(6),
              Text(
                car.description ?? "No description",
                maxLines: 2,
                overflow: .ellipsis,
                style: AppFonts.font12GreyRegular,
              ),
            ],
          ),
        ),
        //
        horizontalSpace(10),
        // Status & Condition
        Column(
          crossAxisAlignment: .end,
          children: [
            if (car.status != null)
              Text(car.status!, style: AppFonts.font12GreyRegular),
            verticalSpace(6),
            if (car.condition != null)
              Container(
                padding: .symmetric(horizontal: 10.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: .circular(6.r),
                ),
                child: Text(
                  car.condition!,
                  style: AppFonts.font12GreyRegular.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
