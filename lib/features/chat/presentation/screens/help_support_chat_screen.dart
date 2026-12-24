import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../manager/chat_cubit.dart';
import '../../manager/chat_state.dart';
import '../widgets/chat_bubble.dart';

/// Help Support Chat (Four.pdf): bubbles, message field and send button.
class HelpSupportChatScreen extends StatefulWidget {
  const HelpSupportChatScreen({super.key});

  @override
  State<HelpSupportChatScreen> createState() => _HelpSupportChatScreenState();
}

class _HelpSupportChatScreenState extends State<HelpSupportChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final cubit = context.read<ChatCubit>();
    if (_input.text.trim().isEmpty || cubit.state.isSending) return;
    cubit.send(_input.text);
    _input.clear();
  }

  /// Keeps the newest bubble in view.
  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomCommonAppBar(text: "Help Support Chat"),
            Expanded(
              child: BlocConsumer<ChatCubit, ChatState>(
                listener: (_, _) => _scrollToEnd(),
                builder: (context, state) => ListView.builder(
                  controller: _scroll,
                  keyboardDismissBehavior: .onDrag,
                  padding: .symmetric(horizontal: 18.w, vertical: 10.h),
                  itemCount: state.messages.length,
                  itemBuilder: (_, index) =>
                      ChatBubble(message: state.messages[index]),
                ),
              ),
            ),
            Padding(
              padding: .fromLTRB(18.w, 6.h, 18.w, 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: .send,
                      onSubmitted: (_) => _send(),
                      style: AppFonts.font14DarkRegular,
                      decoration: InputDecoration(
                        hintText: "Write your message...",
                        hintStyle: AppFonts.font14GreyRegular.copyWith(
                          color: AppColors.drawerColor,
                        ),
                        filled: true,
                        fillColor: AppColors.whiteColor,
                        contentPadding: .symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: .circular(10.r),
                          borderSide: .none,
                        ),
                      ),
                    ),
                  ),
                  horizontalSpace(10),
                  BlocBuilder<ChatCubit, ChatState>(
                    buildWhen: (a, b) => a.isSending != b.isSending,
                    builder: (context, state) => _SendButton(
                      isSending: state.isSending,
                      onPressed: _send,
                    ),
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

class _SendButton extends StatelessWidget {
  const _SendButton({required this.isSending, required this.onPressed});

  final bool isSending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSending
          ? AppColors.primaryColor.withValues(alpha: 0.5)
          : AppColors.primaryColor,
      borderRadius: .circular(10.r),
      child: InkWell(
        borderRadius: .circular(10.r),
        onTap: isSending ? null : onPressed,
        child: SizedBox.square(
          dimension: 46.r,
          child: Center(
            child: isSending
                ? SizedBox.square(
                    dimension: 20.r,
                    child: const CircularProgressIndicator(
                      key: Key("chat_sending"),
                      strokeWidth: 2,
                      color: AppColors.whiteColor,
                    ),
                  )
                : Tooltip(
                    message: "Send",
                    child: SvgPicture.asset(
                      "assets/svgs/send.svg",
                      width: 20.r,
                      colorFilter: const .mode(AppColors.whiteColor, .srcIn),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
