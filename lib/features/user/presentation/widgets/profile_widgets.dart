import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_alert_dialog.dart';
import '../../../../core/widgets/seller_avatar.dart';

/// Initials avatar, name, email and "Edit profile" (Six.pdf).
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    required this.onEdit,
  });

  final String name;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SellerAvatar(name: name, size: 50),
        horizontalSpace(12),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: .ellipsis,
                style: AppFonts.font14DarkSemiBold,
              ),
              if (email.isNotEmpty)
                Text(
                  email,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppFonts.font12GreyRegular.copyWith(
                    color: AppColors.drawerColor,
                  ),
                ),
            ],
          ),
        ),
        InkWell(
          onTap: onEdit,
          borderRadius: .circular(8.r),
          child: Padding(
            padding: .all(6.r),
            child: Column(
              children: [
                SvgPicture.asset(
                  "assets/svgs/edit-pen.svg",
                  width: 18.r,
                  colorFilter: const .mode(AppColors.drawerColor, .srcIn),
                ),
                Text(
                  "Edit profile",
                  style: AppFonts.font12GreyRegular.copyWith(
                    color: AppColors.drawerColor,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "General" / "Support" heading.
class ProfileSectionTitle extends StatelessWidget {
  const ProfileSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(top: 14.h, bottom: 4.h),
      child: Text(text, style: AppFonts.font16DarkSemiBold),
    );
  }
}

/// Icon, label and chevron row.
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    super.key,
    required this.title,
    required this.iconAsset,
    required this.onTap,
  });

  final String title;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(8.r),
      child: Padding(
        padding: .symmetric(vertical: 10.h),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 22.r,
              height: 22.r,
              colorFilter: const .mode(AppColors.drawerColor, .srcIn),
            ),
            horizontalSpace(14),
            Expanded(child: Text(title, style: AppFonts.font14DarkRegular)),
            const Icon(Icons.chevron_right, color: AppColors.drawerColor),
          ],
        ),
      ),
    );
  }
}

/// Teal "This feature is not available yet" dialog (Six.pdf).
Future<void> showNotAvailableDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (dialogContext) => CustomAlertDialog(
      dialogColor: AppColors.accentColor,
      foregroundColor: AppColors.primaryColor,
      dialogIcon: Icons.warning_amber_rounded,
      dialogHeader: "Warning",
      dialogBody: "This feature is not available yet",
      onPressed: () => Navigator.of(dialogContext).pop(),
    ),
  );
}
