import 'package:carzo/core/widgets/custom_common_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_progress_indicator.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../data/models/car_details_model.dart';
import '../../manager/car_details_cubit.dart';
import '../../manager/car_details_state.dart';
import '../widgets/car_details_header.dart';
import '../widgets/car_features_grid.dart';
import '../widgets/car_images_carousel.dart';
import '../widgets/car_seller_row.dart';
import '../widgets/seller_information_sheet.dart';

class CarDetailsScreen extends StatelessWidget {
  const CarDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            const CustomCommonAppBar(text: "Car Details"),
            //
            Expanded(
              child:
                  BlocBuilder<
                    CarDetailsCubit,
                    CarDetailsState<CarDetailsModel>
                  >(
                    builder: (context, state) {
                      return state.when(
                        idle: () => const CustomProgressIndicator(),
                        loading: () => const CustomProgressIndicator(),
                        success: (car) => _CarDetailsBody(car: car),
                        failure: (error) => ErrorScreen(
                          errorText: error.message ?? "Error $error",
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarDetailsBody extends StatelessWidget {
  const _CarDetailsBody({required this.car});

  final CarDetailsModel car;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: .only(top: 12.h),
      child: Column(
        children: [
          // Images
          CarImagesCarousel(images: car.images),
          //
          verticalSpace(18),
          // Details Card
          Container(
            width: .infinity,
            padding: .fromLTRB(18.w, 22.h, 18.w, 24.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: .vertical(top: .circular(20.r)),
            ),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                // Name, Description, Status, Condition
                CarDetailsHeader(car: car),
                //
                Divider(height: 28.h, color: AppColors.greyColor),
                // Seller
                CarSellerRow(car: car),
                //
                verticalSpace(18),
                // Car Features
                Text("Car Features", style: AppFonts.font14DarkSemiBold),
                verticalSpace(12),
                CarFeaturesGrid(features: carFeaturesFor(car)),
                //
                verticalSpace(28),
                // Buy Now
                Padding(
                  padding: .symmetric(horizontal: 12.w),
                  child: CustomButton(
                    text: "Buy Now",
                    onPressed: () => SellerInformationSheet.show(context, car),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
