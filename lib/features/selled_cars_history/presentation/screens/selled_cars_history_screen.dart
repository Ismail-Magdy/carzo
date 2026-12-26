import 'package:carzo/core/helpers/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../../core/widgets/custom_confirm_dialog.dart';
import '../../../../core/widgets/custom_list_view_loading.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../../../core/widgets/no_cars_available.dart';
import '../../../car_details/data/models/car_details_model.dart';
import '../../data/models/advertisement_model.dart';
import '../../manager/my_advertisements_cubit.dart';
import '../../manager/my_advertisements_state.dart';
import '../widgets/advertisement_card.dart';

/// Selled Cars History (Six.pdf): the user's advertisements.
class SelledCarsHistoryScreen extends StatelessWidget {
  const SelledCarsHistoryScreen({super.key});

  Future<void> _delete(BuildContext context, AdvertisementModel ad) async {
    final confirmed = await CustomConfirmDialog.show(
      context,
      dialogColor: AppColors.whiteColor,
      icon: Container(
        decoration: const BoxDecoration(
          color: AppColors.redColor,
          shape: .circle,
        ),
        padding: .all(6.r),
        child: SvgPicture.asset(
          "assets/svgs/trash.svg",
          colorFilter: const .mode(AppColors.whiteColor, .srcIn),
        ),
      ),
      dialogHeader: "Delete Advertisement",
      dialogBody: "Are you sure you want to delete this advertisement?",
      cancelText: "Cancel",
      cancelColor: AppColors.primaryColor,
      confirmText: "Delete",
      confirmColor: AppColors.redColor,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context
        .read<MyAdvertisementsCubit>()
        .deleteAdvertisement(ad);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _open(BuildContext context, AdvertisementModel ad) {
    // Personal advertisements are used cars: open the car behind the ad
    // (full details), or the ad itself when it has none.
    carDetailsStatus = "Used";
    carDetailsId = (ad.hasCar ? ad.carId : ad.id) ?? "";
    context.pushNamed(
      Routes.carDetailsScreen,
      arguments: ad.hasCar ? null : CarDetailsSource.advertisement,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Selled Cars History"),
            verticalSpace(12),
            Expanded(
              child: Padding(
                padding: .symmetric(horizontal: 18.w),
                child:
                    BlocBuilder<
                      MyAdvertisementsCubit,
                      MyAdvertisementsState<List<AdvertisementModel>>
                    >(
                      builder: (context, state) => state.when(
                        idle: () => const CustomListViewLoading(),
                        loading: () => const CustomListViewLoading(),
                        success: (ads) => ads.isEmpty
                            ? const NoCarsAvailable(
                                title: "No Advertisements Yet",
                                message:
                                    "Cars you put up for sale will appear here.",
                              )
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: .only(bottom: 20.h),
                                itemCount: ads.length,
                                separatorBuilder: (_, _) => verticalSpace(14),
                                itemBuilder: (context, index) {
                                  final ad = ads[index];
                                  return AdvertisementCard(
                                    advertisement: ad,
                                    onTap: () => _open(context, ad),
                                    onDelete: () => _delete(context, ad),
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
