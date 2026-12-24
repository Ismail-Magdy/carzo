import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/contact_actions.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../../core/widgets/seller_avatar.dart';
import '../../data/models/company_model.dart';
import '../../data/models/company_type.dart';
import '../widgets/company_contact_button.dart';

/// Route arguments of [CompanyDetailsScreen].
class CompanyDetailsArgs {
  const CompanyDetailsArgs({required this.company, required this.type});

  final CompanyModel company;
  final CompanyType type;
}

/// Big logo, name, description and the Hotline (or Phone Number) /
/// WhatsApp / Location buttons (Three.pdf). Buttons are hidden when the
/// company lacks that contact.
class CompanyDetailsScreen extends StatelessWidget {
  const CompanyDetailsScreen({super.key, required this.args});

  final CompanyDetailsArgs args;

  @override
  Widget build(BuildContext context) {
    final company = args.company;
    final callNumber = company.callNumber;
    final whatsApp = company.whatsAppNumber;
    final location = company.location;
    // A listed hotline is labelled as one whatever the list.
    final phoneLabel = company.hotline != null
        ? "Hotline"
        : args.type.phoneLabel;

    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Company Details"),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: .symmetric(horizontal: 30.w, vertical: 24.h),
                child: Column(
                  children: [
                    SellerAvatar(
                      name: company.name,
                      logoUrl: company.logo,
                      size: 150,
                      borderColor: AppColors.primaryColor,
                    ),
                    verticalSpace(24),
                    Text(
                      company.name ?? "Unknown",
                      textAlign: .center,
                      style: AppFonts.font22DarkSemiBold,
                    ),
                    if (company.description != null) ...[
                      verticalSpace(14),
                      Text(
                        company.description!,
                        textAlign: .center,
                        style: AppFonts.font14GreyRegular.copyWith(
                          color: AppColors.drawerColor,
                        ),
                      ),
                    ],
                    verticalSpace(24),
                    if (callNumber != null) ...[
                      CompanyContactButton(
                        label: phoneLabel,
                        iconAsset: "assets/svgs/call.svg",
                        onTap: () => ContactActions.callPhone(
                          context,
                          callNumber,
                          header: phoneLabel,
                        ),
                      ),
                      verticalSpace(14),
                    ],
                    if (whatsApp != null) ...[
                      CompanyContactButton(
                        label: "WhatsApp",
                        iconAsset: "assets/svgs/Whatsapp.svg",
                        onTap: () =>
                            ContactActions.openWhatsApp(context, whatsApp),
                      ),
                      verticalSpace(14),
                    ],
                    if (location != null)
                      CompanyContactButton(
                        label: "Location",
                        iconAsset: "assets/svgs/location.svg",
                        onTap: () => ContactActions.openLocation(
                          context,
                          location,
                          header: "Location",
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
}
