import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/helpers/contact_actions.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../data/models/car_details_model.dart';
import '../../../../core/widgets/seller_avatar.dart';

/// Seller avatar and name, with quick call and chat (WhatsApp) buttons.
class CarSellerRow extends StatelessWidget {
  const CarSellerRow({super.key, required this.car});

  final CarDetailsModel car;

  @override
  Widget build(BuildContext context) {
    final whatsApp = car.sellerWhatsApp ?? car.sellerPhone;

    return Row(
      children: [
        SellerAvatar(
          name: car.sellerName,
          logoUrl: car.isUsed ? null : car.sellerLogo,
        ),
        horizontalSpace(10),
        Expanded(
          child: Text(
            car.sellerName ?? "Unknown Seller",
            maxLines: 1,
            overflow: .ellipsis,
            style: AppFonts.font14DarkSemiBold,
          ),
        ),
        if (car.sellerPhone != null)
          _CircleIconButton(
            tooltip: "Call seller",
            iconAsset: "assets/svgs/call.svg",
            onTap: () => ContactActions.callPhone(context, car.sellerPhone!),
          ),
        if (whatsApp != null) ...[
          horizontalSpace(8),
          _CircleIconButton(
            tooltip: "Chat with seller",
            iconAsset: "assets/svgs/message-text.svg",
            onTap: () => ContactActions.openWhatsApp(context, whatsApp),
          ),
        ],
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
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
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 42.r,
          height: 42.r,
          decoration: BoxDecoration(
            shape: .circle,
            border: .all(color: AppColors.greyColor, width: 1.5.w),
          ),
          child: Center(
            child: SvgPicture.asset(
              iconAsset,
              width: 20.r,
              colorFilter: const .mode(AppColors.primaryColor, .srcIn),
            ),
          ),
        ),
      ),
    );
  }
}
