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
import '../../data/models/company_model.dart';
import '../../data/models/company_type.dart';
import '../../manager/service_companies_cubit.dart';
import '../../manager/service_companies_state.dart';
import 'company_details_screen.dart';

/// Insurance, Maintenance or Rescue company list, depending on [type].
class ServiceCompaniesScreen extends StatelessWidget {
  const ServiceCompaniesScreen({super.key, required this.type});

  final CompanyType type;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CustomCommonAppBar(text: type.title),
            verticalSpace(12),
            Expanded(
              child: Padding(
                padding: .symmetric(horizontal: 18.w),
                child:
                    BlocBuilder<
                      ServiceCompaniesCubit,
                      ServiceCompaniesState<List<CompanyModel>>
                    >(
                      builder: (context, state) => state.when(
                        idle: () => const CustomListViewLoading(),
                        loading: () => const CustomListViewLoading(),
                        success: (companies) => companies.isEmpty
                            ? const NoCarsAvailable(
                                title: "No Companies Available",
                                message:
                                    "Sorry, there are no companies currently available. Please check back later.",
                              )
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: .only(bottom: 20.h),
                                itemCount: companies.length,
                                separatorBuilder: (_, _) => verticalSpace(14),
                                itemBuilder: (context, index) {
                                  final company = companies[index];
                                  return LogoNameCard(
                                    name: company.name,
                                    logoUrl: company.logo,
                                    onTap: () => context.pushNamed(
                                      Routes.companyDetailsScreen,
                                      arguments: CompanyDetailsArgs(
                                        company: company,
                                        type: type,
                                      ),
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
