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
            leading: Image.asset(
              CarBrands.logoAsset(brand),
              width: 30.r,
              height: 30.r,
              errorBuilder: (_, _, _) => const Icon(Icons.directions_car),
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
