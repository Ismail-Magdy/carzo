import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../helpers/spacing.dart';
import '../themes/app_colors.dart';
import '../themes/app_fonts.dart';
import 'custom_favorite_button.dart';
import 'custom_progress_indicator.dart';

/// Horizontal car card used by list screens (Recommend For You, Used Cars).
class CustomCarListCard extends StatelessWidget {
  const CustomCarListCard({
    super.key,
    required this.title,
    required this.image,
    required this.type,
    required this.location,
    required this.price,
    required this.onTap,
    required this.itemId,
    this.condition,
    this.status,
    this.typeIconAsset = "assets/svgs/car_status.svg",
  });

  final String title;
  final String image;
  final String type;
  final String location;
  final String price;
  final void Function() onTap;
  final String itemId;

  /// Condition saved with the favorite; defaults to [type].
  final String? condition;

  /// `New` or `Used` (saved with a favorite).
  final String? status;

  /// Icon of the [type] row (condition by default, a star for ratings).
  final String typeIconAsset;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      // Background Container
      child: Container(
        margin: .symmetric(horizontal: 18.w, vertical: 6.h),
        width: .infinity,
        height: 110.h,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: .circular(15),
          border: .all(width: 1.w, color: AppColors.greyColor),
        ),
        //
        child: Padding(
          padding: .only(right: 14.w),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              // Image Container
              Container(
                decoration: BoxDecoration(
                  color: AppColors.secondaryGreyColor,
                  borderRadius: .circular(15.r),
                ),
                child: ClipRRect(
                  borderRadius: .circular(12.r),
                  // Image
                  child: CachedNetworkImage(
                    imageUrl: image,
                    width: 155.w,
                    height: 106.5.h,
                    fit: .cover,
                    placeholder: (context, url) {
                      return const Center(child: CustomProgressIndicator());
                    },
                    errorWidget: (context, url, error) {
                      return Center(
                        child: Image.asset(
                          "assets/images/master/carzo_logo.png",
                          width: 100.w,
                          fit: .contain,
                        ),
                      );
                    },
                  ),
                  //
                ),
              ),
              //
              Expanded(
                child: Padding(
                  padding: .symmetric(vertical: 8.h, horizontal: 12.w),
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .spaceAround,
                    children: [
                      // Title
                      Text(
                        title,
                        maxLines: 1,
                        style: AppFonts.font14DarkSemiBold.copyWith(
                          overflow: .ellipsis,
                        ),
                      ),
                      // Type
                      Row(
                        children: [
                          // Type Static Icon
                          SvgPicture.asset(
                            typeIconAsset,
                            colorFilter: const .mode(Color(0xff767676), .srcIn),
                            width: 18.w,
                          ),
                          //
                          horizontalSpace(8),
                          // Type Text
                          Flexible(
                            child: Text(
                              type,
                              maxLines: 1,
                              style: AppFonts.font12GreyRegular.copyWith(
                                overflow: .ellipsis,
                              ),
                            ),
                          ),
                          //
                        ],
                      ),
                      // Location
                      Row(
                        children: [
                          // Location Static Icon
                          SvgPicture.asset(
                            "assets/svgs/location.svg",
                            colorFilter: const .mode(Color(0xff767676), .srcIn),
                            width: 18.w,
                          ),
                          //
                          horizontalSpace(8),
                          // Location Text
                          Flexible(
                            child: Text(
                              location,
                              maxLines: 1,
                              style: AppFonts.font12GreyRegular.copyWith(
                                overflow: .ellipsis,
                              ),
                            ),
                          ),
                          //
                        ],
                      ),
                      // Price
                      Row(
                        children: [
                          // Price Static Icon
                          SvgPicture.asset(
                            "assets/svgs/money.svg",
                            colorFilter: const .mode(Color(0xff767676), .srcIn),
                            width: 18.w,
                          ),
                          //
                          horizontalSpace(8),
                          // Price Text
                          Flexible(
                            child: Text(
                              price,
                              maxLines: 1,
                              style: AppFonts.font12GreyRegular.copyWith(
                                overflow: .ellipsis,
                              ),
                            ),
                          ),
                          //
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              //
              // Favorite Button
              CustomFavoriteButton(
                itemId: itemId,
                name: title,
                condition: condition ?? type,
                dealershipName: location,
                price: int.tryParse(price) ?? 0,
                imageUrl: image,
                status: status,
              ),
              //
            ],
          ),
        ),
      ),
    );
  }
}
