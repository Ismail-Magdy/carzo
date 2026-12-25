import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../data/models/advertisement_model.dart';

/// Photo, name and price, with a trash button (Six.pdf).
class AdvertisementCard extends StatelessWidget {
  const AdvertisementCard({
    super.key,
    required this.advertisement,
    required this.onTap,
    required this.onDelete,
  });

  final AdvertisementModel advertisement;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.greyColor,
      child: Icon(
        Icons.directions_car,
        color: AppColors.whiteColor,
        size: 36.r,
      ),
    );

    return Material(
      color: AppColors.whiteColor,
      borderRadius: .circular(10.r),
      child: InkWell(
        borderRadius: .circular(10.r),
        onTap: onTap,
        child: SizedBox(
          height: 90.h,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: .horizontal(left: Radius.circular(10.r)),
                child: SizedBox(
                  width: 125.w,
                  height: double.infinity,
                  child: advertisement.image == null
                      ? placeholder
                      : CachedNetworkImage(
                          imageUrl: advertisement.image!,
                          fit: .cover,
                          errorWidget: (_, _, _) => placeholder,
                        ),
                ),
              ),
              horizontalSpace(14),
              Expanded(
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      advertisement.title,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.font14DarkSemiBold,
                    ),
                    verticalSpace(10),
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/svgs/money.svg",
                          width: 16.r,
                          colorFilter: const .mode(
                            AppColors.drawerColor,
                            .srcIn,
                          ),
                        ),
                        horizontalSpace(6),
                        Flexible(
                          child: Text(
                            advertisement.price ?? "N/A",
                            overflow: .ellipsis,
                            style: AppFonts.font12GreyRegular.copyWith(
                              color: AppColors.drawerColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: "Delete advertisement",
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onDelete,
                  child: Container(
                    margin: .symmetric(horizontal: 12.w),
                    padding: .all(7.r),
                    decoration: BoxDecoration(
                      shape: .circle,
                      border: .all(color: AppColors.greyColor),
                    ),
                    child: SvgPicture.asset(
                      "assets/svgs/trash.svg",
                      width: 18.r,
                      colorFilter: const .mode(AppColors.drawerColor, .srcIn),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
