import 'package:carzo/features/service_companies/data/models/company_type.dart';
import 'package:carzo/core/helpers/spacing.dart';
import 'package:carzo/features/home/presentation/widgets/custom_drawer_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/helpers/extensions.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key, required this.scaffoldKey});
  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        children: [
          //
          Padding(
            padding: .only(top: 30.h, right: 15.w),
            child: Align(
              alignment: .centerRight,
              child: GestureDetector(
                onTap: () => scaffoldKey.currentState?.closeDrawer(),
                child: SvgPicture.asset(
                  "assets/svgs/close-square.svg",
                  height: 30.h,
                  width: 30.w,
                  colorFilter: const .mode(AppColors.textColor, .srcIn),
                ),
              ),
            ),
          ),
          //
          verticalSpace(30),
          //
          CustomDrawerItem(
            title: "New Cars",
            icon: "assets/svgs/car-brand.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(Routes.newCarsScreen);
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Used Cars",
            icon: "assets/svgs/walk-car.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(Routes.usedCarsScreen);
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Sell Car",
            icon: "assets/svgs/sell-car.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(Routes.sellCarScreen);
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Car\nShowrooms",
            icon: "assets/svgs/company.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(Routes.carShowroomsScreen);
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Insurance\nCompanies",
            icon: "assets/svgs/insurance-companey.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(
                Routes.serviceCompaniesScreen,
                arguments: CompanyType.insurance,
              );
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Maintenance\nCompanies",
            icon: "assets/svgs/mainainance-companies.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(
                Routes.serviceCompaniesScreen,
                arguments: CompanyType.maintenance,
              );
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Rescue\nCompanies",
            icon: "assets/svgs/rescue-companies.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(
                Routes.serviceCompaniesScreen,
                arguments: CompanyType.rescue,
              );
            },
          ),
          //
          verticalSpace(15),
          //
          CustomDrawerItem(
            title: "Settings",
            icon: "assets/svgs/setting.svg",
            onTap: () {
              scaffoldKey.currentState?.closeDrawer();
              context.pushNamed(Routes.userScreen);
            },
          ),
          //
        ],
      ),
    );
  }
}
