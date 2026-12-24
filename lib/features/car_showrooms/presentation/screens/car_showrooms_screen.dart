import 'package:carzo/core/helpers/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../../core/widgets/custom_list_view_loading.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../../../core/widgets/logo_name_card.dart';
import '../../../../core/widgets/no_cars_available.dart';
import '../../data/models/showroom_model.dart';
import '../../manager/car_showrooms_cubit.dart';
import '../../manager/car_showrooms_state.dart';

class CarShowroomsScreen extends StatelessWidget {
  const CarShowroomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Car Showrooms"),
            verticalSpace(12),
            Expanded(
              child: Padding(
                padding: .symmetric(horizontal: 18.w),
                child:
                    BlocBuilder<
                      CarShowroomsCubit,
                      CarShowroomsState<List<ShowroomModel>>
                    >(
                      builder: (context, state) => state.when(
                        idle: () => const CustomListViewLoading(),
                        loading: () => const CustomListViewLoading(),
                        success: (showrooms) => showrooms.isEmpty
                            ? const NoCarsAvailable(
                                title: "No Showrooms Available",
                                message:
                                    "Sorry, there are no showrooms currently available. Please check back later.",
                              )
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: .only(bottom: 20.h),
                                itemCount: showrooms.length,
                                separatorBuilder: (_, _) => verticalSpace(14),
                                itemBuilder: (context, index) {
                                  final showroom = showrooms[index];
                                  return LogoNameCard(
                                    name: showroom.name,
                                    logoUrl: showroom.logo,
                                    onTap: () => context.pushNamed(
                                      Routes.showroomDetailsScreen,
                                      arguments: showroom,
                                    ),
                                  );
                                },
                              ),
                        failure: (error) => ErrorScreen(
                          errorText: error.message ?? "Error $error",
                        ),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
