import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../../core/widgets/custom_grid_view_loading.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../../../core/widgets/no_cars_available.dart';
import '../../data/models/showroom_model.dart';
import '../../manager/car_showrooms_state.dart';
import '../../manager/showroom_cars_cubit.dart';
import '../widgets/showroom_cars_grid_view.dart';
import '../widgets/showroom_details_header.dart';

/// Showroom header with contact buttons, then its cars (Three.pdf).
class ShowroomDetailsScreen extends StatelessWidget {
  const ShowroomDetailsScreen({super.key, required this.showroom});

  final ShowroomModel showroom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Showroom Details"),
            verticalSpace(12),
            Expanded(
              child: Padding(
                padding: .symmetric(horizontal: 18.w),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: ShowroomDetailsHeader(showroom: showroom),
                    ),
                    BlocBuilder<
                      ShowroomCarsCubit,
                      CarShowroomsState<List<AllCarsModel>>
                    >(
                      builder: (context, state) => state.when(
                        idle: _loading,
                        loading: _loading,
                        success: (cars) => cars.isEmpty
                            ? const SliverFillRemaining(
                                hasScrollBody: false,
                                child: NoCarsAvailable(),
                              )
                            : ShowroomCarsGridView(cars: cars),
                        failure: (error) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: ErrorScreen(
                            errorText: error.message ?? "Error $error",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _loading() => SliverPadding(
    padding: .only(top: 14.h),
    sliver: SliverToBoxAdapter(
      child: SizedBox(height: 520.h, child: const CustomGridViewLoading()),
    ),
  );
}
