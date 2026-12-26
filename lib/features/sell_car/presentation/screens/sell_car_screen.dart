import 'package:carzo/core/helpers/extensions.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:carzo/features/recommend_for_you/manager/all_cars_cubit.dart';
import 'package:carzo/features/recommend_for_you/manager/all_cars_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_car_list_card.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../home/presentation/widgets/custom_two_texts.dart';
import '../widgets/sell_car_dialogs.dart';
import '../widgets/sell_option_card.dart';

/// Sell Car hub (Five.pdf): Personal / New / Used, then Recommended For You.
class SellCarScreen extends StatelessWidget {
  const SellCarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Sell Car"),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: .symmetric(vertical: 16.h),
                children: [
                  Padding(
                    padding: .symmetric(horizontal: 18.w),
                    child: Column(
                      children: [
                        SellOptionCard(
                          title: "Personal Car",
                          imageAsset: "assets/images/photos/personal_car.png",
                          onTap: () =>
                              context.pushNamed(Routes.sellPersonalCarScreen),
                        ),
                        verticalSpace(14),
                        // New and used cars are sold by showrooms only.
                        SellOptionCard(
                          title: "New Car",
                          imageAsset: "assets/images/photos/sell-new-car.png",
                          onTap: () =>
                              SellCarDialogs.showImportantNote(context, "new"),
                        ),
                        verticalSpace(14),
                        SellOptionCard(
                          title: "Used Car",
                          imageAsset: "assets/images/photos/sell-used-car.png",
                          onTap: () =>
                              SellCarDialogs.showImportantNote(context, "used"),
                        ),
                      ],
                    ),
                  ),
                  verticalSpace(40),
                  CustomTwoTexts(
                    leftText: "Recommended For You",
                    onTap: () =>
                        context.pushNamed(Routes.recommendForYouScreen),
                  ),
                  verticalSpace(12),
                  const _RecommendedRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal row of recommended cars; hidden when there are none.
class _RecommendedRow extends StatelessWidget {
  const _RecommendedRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllCarsCubit, AllCarsState<List<AllCarsModel>>>(
      builder: (context, state) {
        final cars = state.maybeWhen(
          success: (cars) => cars.take(5).toList(),
          orElse: () => null,
        );
        if (cars == null) {
          final loading = state.maybeWhen(
            idle: () => true,
            loading: () => true,
            orElse: () => false,
          );
          return SizedBox(
            height: 120.h,
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryColor,
                    ),
                  )
                : null,
          );
        }
        if (cars.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 120.h,
          child: ListView.separated(
            scrollDirection: .horizontal,
            // One full-width card per page.
            physics: const PageScrollPhysics(parent: BouncingScrollPhysics()),
            itemCount: cars.length,
            // The card's own 18.w margins inset and separate the cards.
            separatorBuilder: (_, _) => const SizedBox.shrink(),
            itemBuilder: (context, index) {
              final car = cars[index];
              final image = car.url
                  ?.map((u) => u.url)
                  .whereType<String>()
                  .firstOrNull;
              // Full width, as on Used Cars: the card's 155.w image leaves
              // too little room for its text in anything narrower.
              return SizedBox(
                width: MediaQuery.sizeOf(context).width,
                child: CustomCarListCard(
                  image: image ?? "",
                  title: car.carName ?? "Unknown",
                  type: car.condition ?? "N/A",
                  typeIconAsset: "assets/svgs/car_status.svg",
                  condition: car.condition,
                  location: car.dealershipName ?? "Unknown",
                  price: car.price?.toString() ?? "N/A",
                  itemId: car.carId?.toString() ?? "",
                  status: car.status,
                  onTap: () {
                    carDetailsStatus = car.status ?? "New";
                    carDetailsId = car.carId.toString();
                    context.pushNamed(Routes.carDetailsScreen);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
