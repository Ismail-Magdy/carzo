import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// Dealership logo, or the seller's initials when there is no logo
/// (personal ads, Six.pdf).
class SellerAvatar extends StatelessWidget {
  const SellerAvatar({
    super.key,
    required this.name,
    this.logoUrl,
    this.size = 55,
  });

  final String? name;
  final String? logoUrl;
  final double size;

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
      decoration: const BoxDecoration(
        color: AppColors.primaryColor,
        shape: .circle,
      ),
      clipBehavior: .antiAlias,
      child: logoUrl == null
          ? initials
          : CachedNetworkImage(
              imageUrl: logoUrl!,
              fit: .cover,
              errorWidget: (context, url, error) => initials,
            ),
    );
  }
}
