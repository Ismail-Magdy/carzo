import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/contact_actions.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/seller_avatar.dart';
import '../../data/models/showroom_model.dart';

/// Logo, name and the Location / Phone / WhatsApp / Facebook buttons.
/// A button is shown only when the showroom has that contact.
class ShowroomDetailsHeader extends StatelessWidget {
  const ShowroomDetailsHeader({super.key, required this.showroom});

  final ShowroomModel showroom;

  @override
  Widget build(BuildContext context) {
    final location = showroom.location;
    final phone = showroom.phone;
    final whatsApp = showroom.whatsAppNumber;
    final facebook = showroom.facebook;

    final buttons = <Widget>[
      if (location != null)
        _ContactButton(
          tooltip: "Location",
          iconAsset: "assets/svgs/location.svg",
          onTap: () => ContactActions.openLocation(
            context,
            location,
            header: "Location",
          ),
        ),
      if (phone != null)
        _ContactButton(
          tooltip: "Phone Number",
          iconAsset: "assets/svgs/call.svg",
          onTap: () => ContactActions.callPhone(context, phone),
        ),
      if (whatsApp != null)
        _ContactButton(
          tooltip: "WhatsApp",
          iconAsset: "assets/svgs/Whatsapp.svg",
          onTap: () => ContactActions.openWhatsApp(context, whatsApp),
        ),
      if (facebook != null)
        _ContactButton(
          tooltip: "Facebook",
          iconAsset: "assets/svgs/face_book.svg",
          onTap: () => ContactActions.openFacebook(context, facebook),
        ),
    ];

    return Container(
      padding: .symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: .circular(10.r),
      ),
      child: Row(
        children: [
          SellerAvatar(
            name: showroom.name,
            logoUrl: showroom.logo,
            size: 80,
            borderColor: AppColors.primaryColor,
          ),
          horizontalSpace(12),
          Expanded(
            child: Column(
              children: [
                Text(
                  showroom.name ?? "Unknown",
                  textAlign: .center,
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: AppFonts.font16DarkSemiBold,
                ),
                if (buttons.isNotEmpty) ...[
                  verticalSpace(10),
                  Wrap(
                    alignment: .center,
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: buttons,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.tooltip,
    required this.iconAsset,
    required this.onTap,
  });

  final String tooltip;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.primaryColor,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 36.r,
            child: Center(
              child: SvgPicture.asset(
                iconAsset,
                width: 18.r,
                height: 18.r,
                colorFilter: const .mode(AppColors.whiteColor, .srcIn),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
