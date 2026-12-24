import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/helpers/contact_actions.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../data/models/car_details_model.dart';
import '../../../../core/widgets/seller_avatar.dart';

/// "Buy Now" bottom sheet: seller avatar and name, with buttons for the
/// contact options the seller provides (Phone Number, WhatsApp, Location).
class SellerInformationSheet extends StatelessWidget {
  const SellerInformationSheet({super.key, required this.car});

  final CarDetailsModel car;

  static Future<void> show(BuildContext context, CarDetailsModel car) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(25.r)),
      ),
      builder: (_) => SellerInformationSheet(car: car),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phone = car.sellerPhone;
    final whatsApp = car.sellerWhatsApp ?? car.sellerPhone;
    final location = car.sellerLocation;
    final hasContact = phone != null || whatsApp != null || location != null;

    return SafeArea(
      child: Padding(
        padding: .fromLTRB(30.w, 24.h, 30.w, 24.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            // Title
            Text("Seller Information", style: AppFonts.font18WhiteBold),
            verticalSpace(18),
            // Seller
            Row(
              mainAxisAlignment: .center,
              children: [
                SellerAvatar(
                  name: car.sellerName,
                  logoUrl: car.isUsed ? null : car.sellerLogo,
                  size: 48,
                ),
                horizontalSpace(12),
                Flexible(
                  child: Text(
                    car.sellerName ?? "Unknown Seller",
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppFonts.font16WhiteRegular,
                  ),
                ),
              ],
            ),
            verticalSpace(20),
            // Contact Buttons
            if (!hasContact)
              Text(
                "No contact information available.",
                style: AppFonts.font15WhiteRegular,
              ),
            if (phone != null)
              _SheetButton(
                text: "Phone Number",
                iconAsset: "assets/svgs/call.svg",
                onTap: () => ContactActions.callPhone(context, phone),
              ),
            if (whatsApp != null)
              _SheetButton(
                text: "WhatsApp",
                iconAsset: "assets/svgs/Whatsapp.svg",
                onTap: () => ContactActions.openWhatsApp(context, whatsApp),
              ),
            if (location != null)
              _SheetButton(
                text: "Location",
                iconAsset: "assets/svgs/location.svg",
                onTap: () => ContactActions.openLocation(context, location),
              ),
          ],
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.text,
    required this.iconAsset,
    required this.onTap,
  });

  final String text;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(bottom: 14.h),
      child: Material(
        color: AppColors.whiteColor,
        borderRadius: .circular(8.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: .circular(8.r),
          child: SizedBox(
            height: 50.h,
            child: Row(
              children: [
                horizontalSpace(20),
                SvgPicture.asset(
                  iconAsset,
                  width: 20.r,
                  colorFilter: const .mode(AppColors.primaryColor, .srcIn),
                ),
                Expanded(
                  child: Text(
                    text,
                    textAlign: .center,
                    style: AppFonts.font18DarkSemiBold,
                  ),
                ),
                horizontalSpace(40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
