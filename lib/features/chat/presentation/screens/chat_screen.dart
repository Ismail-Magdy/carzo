import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/helpers/support_contacts.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../home/presentation/widgets/custom_app_bar.dart';
import '../widgets/chat_option_card.dart';

/// Chat tab (Four.pdf): Customer Service Center.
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
