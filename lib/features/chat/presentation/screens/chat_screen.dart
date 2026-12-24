import 'package:carzo/core/helpers/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/helpers/support_contacts.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../home/presentation/widgets/custom_app_bar.dart';
import '../widgets/chat_option_card.dart';

/// Chat tab (Four.pdf): Help Support Chat and Customer Service Center.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomAppBar(),
            verticalSpace(10),
            Padding(
              padding: .symmetric(horizontal: 18.w),
              child: Column(
                children: [
                  ChatOptionCard(
                    title: "Help Support Chat",
                    imageAsset: "assets/images/photos/chat_bot.png",
                    onTap: () =>
                        context.pushNamed(Routes.helpSupportChatScreen),
                  ),
                  verticalSpace(16),
                  ChatOptionCard(
                    title: "Customer Service Center",
                    imageAsset: "assets/images/photos/customer_service.png",
                    onTap: () => SupportContacts.emailCustomerService(context),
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
