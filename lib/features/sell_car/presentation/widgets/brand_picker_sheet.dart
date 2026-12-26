import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/car_brands.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// Scrollable brand list with logos (Five.pdf); returns the chosen brand.
Future<String?> showBrandPickerSheet(BuildContext context, {String? selected}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.whiteColor,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (_, scrollController) => ListView.builder(
        controller: scrollController,
        padding: .symmetric(vertical: 12.h),
        itemCount: CarBrands.names.length,
        itemBuilder: (_, index) {
          final brand = CarBrands.names[index];
          final isSelected = brand == selected;
          return ListTile(
            // The brand logos are white: show them on the primary color.
            leading: Container(
              width: 36.r,
              height: 36.r,
              padding: .all(5.r),
              decoration: const BoxDecoration(
                color: AppColors.primaryColor,
                shape: .circle,
              ),
              child: Image.asset(
                CarBrands.logoAsset(brand),
                errorBuilder: (_, _, _) => const Icon(
                  Icons.directions_car,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
            title: Text(brand, style: AppFonts.font14DarkRegular),
            trailing: isSelected
                ? const Icon(Icons.check_circle, color: AppColors.primaryColor)
                : null,
            onTap: () => Navigator.of(sheetContext).pop(brand),
          );
        },
      ),
    ),
  );
}
