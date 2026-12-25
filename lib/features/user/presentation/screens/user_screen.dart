import 'package:carzo/core/helpers/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/auth_session.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/helpers/shared_pref_helper.dart';
import '../../../../core/helpers/support_contacts.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../../core/widgets/custom_confirm_dialog.dart';
import '../../../service_companies/data/models/company_type.dart';
import '../widgets/profile_widgets.dart';

/// User Profile (Four.pdf / Six.pdf): who is logged in, shortcuts to every
/// section, support and Log out.
class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await CustomConfirmDialog.show(
      context,
      icon: const Icon(Icons.logout, color: AppColors.whiteColor),
      dialogHeader: "Log out",
      dialogBody: "Are you sure you want to log out?",
      confirmText: "Log out",
    );
    if (!confirmed) return;
    await AuthSession.logout();
    if (context.mounted) context.pushNamedAndRemoveAll(Routes.loginScreen);
  }

  @override
  Widget build(BuildContext context) {
    final storedName = SharedPrefHelper.getString(SharedPrefKeys.userName);
    final name = storedName.isEmpty ? "Guest" : storedName;
    final email = SharedPrefHelper.getString(SharedPrefKeys.userEmail);

    void open(String route, [Object? arguments]) =>
        context.pushNamed(route, arguments: arguments);

    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomCommonAppBar(text: "User Profile"),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: .fromLTRB(18.w, 8.h, 18.w, 24.h),
                children: [
                  ProfileHeader(
                    name: name,
                    email: email,
                    onEdit: () => showNotAvailableDialog(context),
                  ),
                  const ProfileSectionTitle("General"),
                  ProfileRow(
                    title: "Notifications",
                    iconAsset: "assets/svgs/notification.svg",
                    onTap: () => open(Routes.notificationScreen),
                  ),
                  ProfileRow(
                    title: "Selled Cars History",
                    iconAsset: "assets/svgs/steering-wheel.svg",
                    onTap: () => open(Routes.selledCarsHistoryScreen),
                  ),
                  ProfileRow(
                    title: "Sell Car",
                    iconAsset: "assets/svgs/sell-car.svg",
                    onTap: () => open(Routes.sellCarScreen),
                  ),
                  ProfileRow(
                    title: "Car Showrooms",
                    iconAsset: "assets/svgs/company.svg",
                    onTap: () => open(Routes.carShowroomsScreen),
                  ),
                  ProfileRow(
                    title: "Insurance Companies",
                    iconAsset: "assets/svgs/insurance-companey.svg",
                    onTap: () => open(
                      Routes.serviceCompaniesScreen,
                      CompanyType.insurance,
                    ),
                  ),
                  ProfileRow(
                    title: "Maintenance Companies",
                    iconAsset: "assets/svgs/mainainance-companies.svg",
                    onTap: () => open(
                      Routes.serviceCompaniesScreen,
                      CompanyType.maintenance,
                    ),
                  ),
                  ProfileRow(
                    title: "Rescue Companies",
                    iconAsset: "assets/svgs/rescue-companies.svg",
                    onTap: () =>
                        open(Routes.serviceCompaniesScreen, CompanyType.rescue),
                  ),
                  ProfileRow(
                    title: "New Cars",
                    iconAsset: "assets/svgs/car-brand.svg",
                    onTap: () => open(Routes.newCarsScreen),
                  ),
                  ProfileRow(
                    title: "Used Cars",
                    iconAsset: "assets/svgs/walk-car.svg",
                    onTap: () => open(Routes.usedCarsScreen),
                  ),
                  const ProfileSectionTitle("Support"),
                  ProfileRow(
                    title: "Help Support Chat",
                    iconAsset: "assets/svgs/ai_bot.svg",
                    onTap: () => open(Routes.helpSupportChatScreen),
                  ),
                  ProfileRow(
                    title: "Customer Service",
                    iconAsset: "assets/svgs/support.svg",
                    onTap: () => SupportContacts.emailCustomerService(context),
                  ),
                  ProfileRow(
                    title: "Invite Friends",
                    iconAsset: "assets/svgs/add-user.svg",
                    onTap: SupportContacts.inviteFriends,
                  ),
                  ProfileRow(
                    title: "Privacy Policy",
                    iconAsset: "assets/svgs/privacy-policy.svg",
                    onTap: () => open(Routes.privacyPolicyScreen),
                  ),
                  ProfileRow(
                    title: "Log out",
                    iconAsset: "assets/svgs/logout.svg",
                    onTap: () => _logout(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
