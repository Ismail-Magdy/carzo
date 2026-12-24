import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../themes/app_colors.dart';
import '../themes/app_fonts.dart';

/// Round logo of a dealership, showroom or company, or the name's initials
/// when there is no logo (personal ads, Six.pdf).
class SellerAvatar extends StatelessWidget {
  const SellerAvatar({
    super.key,
    required this.name,
    this.logoUrl,
    this.size = 55,
    this.borderColor,
  });

  final String? name;
  final String? logoUrl;
  final double size;

  /// Optional ring around the logo (Car Showrooms list, Three.pdf).
  final Color? borderColor;

  /// `ahmed_hany` → `AH`, `Four Brothers` → `FB`, `Kia` → `K`.
  static String initialsOf(String? name) {
    final parts = (name ?? '')
        .split(RegExp(r'[\s_\-.]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = Center(
      child: Text(
        initialsOf(name),
        style: AppFonts.font18WhiteBold.copyWith(fontSize: (size * 0.36).sp),
      ),
    );

    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        shape: .circle,
        border: borderColor == null
            ? null
            : .all(color: borderColor!, width: 3.r),
      ),
      clipBehavior: .antiAlias,
      child: logoUrl == null
          ? initials
          : CachedNetworkImage(
              imageUrl: logoUrl!,
              fit: .cover,
              placeholder: (context, url) => const ColoredBox(
                color: AppColors.whiteColor,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => initials,
            ),
    );
  }
}
