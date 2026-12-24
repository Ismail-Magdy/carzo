import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/brand_filter_chips.dart';
import '../../../../core/widgets/custom_grid_view_loading.dart';
import '../../../../core/widgets/error_screen.dart';
import '../../../../core/widgets/no_cars_available.dart';
import '../../../home/presentation/widgets/custom_app_bar.dart';
import '../../data/models/search_car_model.dart';
import '../../manager/search_cubit.dart';
import '../../manager/search_state.dart';
import '../widgets/search_results_grid_view.dart';
import '../widgets/search_text_field.dart';

/// Search tab: header, search field, brand chips and the results grid.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();

    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomAppBar(),
            //
            verticalSpace(5),
            // Search Field
            Padding(
              padding: .symmetric(horizontal: 18.w),
              child: SearchTextField(
                initialText: cubit.query,
                onChanged: cubit.search,
              ),
            ),
            //
            verticalSpace(16),
            // Brand Filter
            BlocBuilder<SearchCubit, SearchState<List<SearchCarModel>>>(
              builder: (context, state) => BrandFilterChips(
                selectedBrand: cubit.selectedBrand,
                onSelected: (brand) {
                  if (brand != cubit.selectedBrand) cubit.selectBrand(brand);
                },
              ),
            ),
            // Results
            Expanded(
              child: Padding(
                padding: .symmetric(horizontal: 18.w),
                child: BlocBuilder<SearchCubit, SearchState<List<SearchCarModel>>>(
                  builder: (context, state) => state.when(
                    idle: () => const Center(child: CustomGridViewLoading()),
                    loading: () => const Center(child: CustomGridViewLoading()),
                    success: (cars) => cars.isEmpty
                        ? const NoCarsAvailable(
                            message:
                                "No cars match your search. Try another name or brand.",
                          )
                        : SearchResultsGridView(cars: cars),
                    failure: (error) =>
                        ErrorScreen(errorText: error.message ?? "Error $error"),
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
