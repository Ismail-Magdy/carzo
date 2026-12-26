import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../helpers/car_brands.dart';
import '../helpers/spacing.dart';
import '../themes/app_colors.dart';
import '../themes/app_fonts.dart';

/// Horizontal "ALL / BMW / Mercedes ..." brand filter (New Cars, Search).
/// The selected chip is a filled pill; the others show logo and name.
class BrandFilterChips extends StatelessWidget {
  const BrandFilterChips({
    super.key,
    required this.selectedBrand,
    required this.onSelected,
    this.brands = CarBrands.names,
  });

  final String selectedBrand;
  final ValueChanged<String> onSelected;
  final List<String> brands;

  @override
  Widget build(BuildContext context) {
    final items = [CarBrands.all, ...brands];

    return SizedBox(
      height: 48.h,
      child: ListView.separated(
        scrollDirection: .horizontal,
        padding: .symmetric(horizontal: 18.w),
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => horizontalSpace(8),
        itemBuilder: (context, index) {
          final brand = items[index];
          return _BrandChip(
            brand: brand,
            isSelected: brand == selectedBrand,
            onTap: () => onSelected(brand),
          );
        },
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip({
    required this.brand,
    required this.isSelected,
    required this.onTap,
  });

  final String brand;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: brand,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: .only(left: 4.w, right: isSelected ? 18.w : 6.w),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            borderRadius: .circular(30.r),
          ),
          child: Row(
            children: [
              // Logo: brand logos are white (shown on the primary color, as
              // on the Brands screen); the colored "all cars" logo on white.
              Container(
                width: 40.r,
                height: 40.r,
                padding: .all(6.r),
                decoration: BoxDecoration(
                  color: brand == CarBrands.all
                      ? AppColors.whiteColor
                      : AppColors.primaryColor,
                  shape: .circle,
                  border: isSelected
                      ? .all(color: AppColors.whiteColor, width: 1.5)
                      : null,
                ),
                child: Image.asset(
                  CarBrands.logoAsset(brand),
                  fit: .contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              horizontalSpace(10),
              // Name
              Text(
                CarBrands.label(brand),
                style: isSelected
                    ? AppFonts.font14DarkSemiBold.copyWith(
                        color: AppColors.whiteColor,
                      )
                    : AppFonts.font14GreyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
