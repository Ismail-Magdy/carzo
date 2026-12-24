import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';

/// One part of the policy: a heading, optional sub-heading and paragraphs.
class PolicySection {
  const PolicySection(this.title, this.paragraphs, {this.subtitle});

  final String title;
  final String? subtitle;
  final List<String> paragraphs;
}

/// Privacy Policy (Five.pdf).
///
/// NOTE: the design shows only the start of the policy; the opening and
/// "What Information We Collect" follow it, the rest is general wording
/// to replace with Carzo's approved policy.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const List<PolicySection> sections = [
    PolicySection("Welcome to Carzo!", [
      "At Carzo, we care deeply about your privacy. This Privacy Policy "
          "outlines how we collect, use, and protect your personal "
          "information when you interact with our car browsing and "
          "selection app (\"App\"). By using Carzo, you agree to the "
          "practices described below. If you don't agree, please don't use "
          "the App.",
    ]),
    PolicySection("What Information We Collect", [
      "• Account Details: When you sign up, we collect your name, email "
          "address, phone number, and password.",
      "• Profile Preferences: This includes any information you add to "
          "personalize your experience—like favorite vehicles, saved "
          "filters, and selections.",
      "• Support Interactions: Any messages or communications you send to "
          "our customer support.",
    ], subtitle: "Information You Provide"),
    PolicySection("", [
      "• Device Data: This includes your mobile device's type, operating "
          "system, unique identifiers, mobile network, and IP address.",
      "• App Usage: We track how you use Carzo, like what cars you view "
          "and which features you use, to improve the App.",
    ], subtitle: "Information We Collect Automatically"),
    PolicySection("How We Use Your Information", [
      "We use your information to run and improve the App, show cars and "
          "services that match your interests, publish the advertisements "
          "you create, respond to your messages, and keep the App secure.",
    ]),
    PolicySection("Sharing Your Information", [
      "We do not sell your personal information. The details you put in an "
          "advertisement, such as your phone number and car location, are "
          "shown to other users so they can contact you. We may share data "
          "with service providers who help us run the App, or when the law "
          "requires it.",
    ]),
    PolicySection("Your Choices", [
      "You can update your details, delete your advertisements, or log out "
          "at any time. To delete your account or ask about your data, "
          "contact our Customer Service from the Chat tab.",
    ]),
    PolicySection("Changes to This Policy", [
      "We may update this policy from time to time. Continuing to use "
          "Carzo after a change means you accept the updated policy.",
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final bodyStyle = AppFonts.font12GreyRegular.copyWith(
      color: AppColors.drawerColor,
      height: 1.5,
    );

    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Privacy Policy"),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: .fromLTRB(22.w, 16.h, 22.w, 30.h),
                children: [
                  Center(
                    child: SvgPicture.asset(
                      "assets/svgs/privacy-policy.svg",
                      width: 70.r,
                      colorFilter: const .mode(AppColors.primaryColor, .srcIn),
                    ),
                  ),
                  verticalSpace(10),
                  Center(
                    child: Text(
                      "Privacy Policy",
                      style: AppFonts.font18DarkSemiBold,
                    ),
                  ),
                  for (final section in sections) ...[
                    if (section.title.isNotEmpty) ...[
                      verticalSpace(20),
                      Text(section.title, style: AppFonts.font16DarkSemiBold),
                    ],
                    if (section.subtitle != null) ...[
                      verticalSpace(10),
                      Text(
                        section.subtitle!,
                        style: AppFonts.font14DarkRegular,
                      ),
                    ],
                    for (final paragraph in section.paragraphs) ...[
                      verticalSpace(8),
                      Text(paragraph, style: bodyStyle),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
