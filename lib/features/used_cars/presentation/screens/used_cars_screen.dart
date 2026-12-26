import 'package:carzo/core/helpers/extensions.dart';
import 'package:carzo/core/widgets/custom_car_list_card.dart';
import 'package:carzo/core/widgets/custom_common_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_list_view_loading.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../../../core/widgets/no_cars_available.dart';
import '../../data/models/used_car_model.dart';
import '../../manager/used_cars_cubit.dart';
import '../../manager/used_cars_state.dart';

class UsedCarsScreen extends StatelessWidget {
  const UsedCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            const CustomCommonAppBar(text: "Used Cars"),
            //
            Expanded(
              child:
                  BlocBuilder<UsedCarsCubit, UsedCarsState<List<UsedCarModel>>>(
                    builder: (context, state) {
                      return state.when(
                        idle: () =>
                            const Center(child: CustomListViewLoading()),
                        loading: () =>
                            const Center(child: CustomListViewLoading()),
                        success: (usedCars) {
                          if (usedCars.isEmpty) return const NoCarsAvailable();
                          return ListView.builder(
                            itemCount: usedCars.length,
                            physics: const BouncingScrollPhysics(),
                            padding: .only(top: 8.h, bottom: 28.h),
                            itemBuilder: (context, index) {
                              final car = usedCars[index];
                              return CustomCarListCard(
                                image: car.firstImage ?? "",
                                title: car.carName ?? "Unknown Car",
                                // The design shows a star rating here.
                                type: car.rating ?? "N/A",
                                typeIconAsset: "assets/svgs/star.svg",
                                condition: car.condition ?? "Used",
                                location: car.dealershipName ?? "Unknown",
                                price: car.price?.toString() ?? "N/A",
                                itemId: car.carId.toString(),
                                status: car.status,
                                onTap: () {
                                  carDetailsStatus = car.status ?? "Used";
                                  carDetailsId = car.carId.toString();
                                  context.pushNamed(Routes.carDetailsScreen);
                                },
                              );
                            },
                          );
                        },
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
