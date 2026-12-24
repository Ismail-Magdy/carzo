import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../data/models/chat_message.dart';

/// User messages: white, right. Replies: teal, left (Four.pdf). Replies are
/// shown as plain text, markdown symbols included, as in the design.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final radius = Radius.circular(12.r);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: .symmetric(vertical: 5.h),
          padding: .symmetric(horizontal: 12.w, vertical: 9.h),
          decoration: BoxDecoration(
            color: isUser ? AppColors.whiteColor : AppColors.accentColor,
            borderRadius: BorderRadius.only(
              topLeft: radius,
              topRight: radius,
              bottomLeft: isUser ? radius : Radius.zero,
              bottomRight: isUser ? Radius.zero : radius,
            ),
          ),
          child: SelectableText(
            message.text,
            style: AppFonts.font12GreyRegular.copyWith(
              color: message.isError
                  ? AppColors.redColor
                  : AppColors.blackColor.withValues(alpha: 0.8),
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
