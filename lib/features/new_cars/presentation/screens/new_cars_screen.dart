import 'package:carzo/core/widgets/custom_common_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/brand_filter_chips.dart';
import '../../../../core/widgets/custom_grid_view_loading.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../../../core/widgets/no_cars_available.dart';
import '../../data/models/new_car_model.dart';
import '../../manager/new_cars_cubit.dart';
import '../../manager/new_cars_state.dart';
import '../widgets/new_cars_grid_view.dart';

class NewCarsScreen extends StatelessWidget {
  const NewCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // AppBar
            const CustomCommonAppBar(text: "New Cars"),
            //
            verticalSpace(12),
            //
            BlocBuilder<NewCarsCubit, NewCarsState<List<NewCarModel>>>(
              builder: (context, state) {
                // Brand Filter
                final cubit = context.read<NewCarsCubit>();
                return BrandFilterChips(
                  selectedBrand: cubit.selectedBrand,
                  onSelected: (brand) {
                    if (brand != cubit.selectedBrand) cubit.emitNewCars(brand);
                  },
                );
              },
            ),
            //
            Expanded(
              child: Padding(
                padding: .symmetric(horizontal: 18.w),
                child:
                    BlocBuilder<NewCarsCubit, NewCarsState<List<NewCarModel>>>(
                      builder: (context, state) {
                        return state.when(
                          idle: () =>
                              const Center(child: CustomGridViewLoading()),
                          loading: () =>
                              const Center(child: CustomGridViewLoading()),
                          success: (newCars) {
                            if (newCars.isEmpty) {
                              return const NoCarsAvailable();
                            }
                            return NewCarsGridView(newCars: newCars);
                          },
                          failure: (error) => ErrorScreen(
                            errorText: error.message ?? "Error $error",
                          ),
                        );
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
