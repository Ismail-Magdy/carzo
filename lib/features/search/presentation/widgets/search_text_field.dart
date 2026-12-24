import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// White "Search your dream car....." field with a clear (x) button.
class SearchTextField extends StatefulWidget {
  const SearchTextField({
    super.key,
    required this.initialText,
    required this.onChanged,
  });

  final String initialText;
  final ValueChanged<String> onChanged;

  @override
  State<SearchTextField> createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends State<SearchTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged("");
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: .circular(10),
      borderSide: const BorderSide(color: AppColors.greyColor),
    );

    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: .search,
      style: AppFonts.font14GreyRegular.copyWith(color: AppColors.blackColor),
      decoration: InputDecoration(
        hintText: "Search your dream car.....",
        hintStyle: AppFonts.font14GreyRegular,
        filled: true,
        fillColor: AppColors.whiteColor,
        contentPadding: .symmetric(vertical: 14.h),
        prefixIcon: Padding(
          padding: .symmetric(horizontal: 14.w),
          child: SvgPicture.asset(
            "assets/svgs/search-normal.svg",
            colorFilter: const .mode(AppColors.drawerColor, .srcIn),
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 48.w),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: "Clear",
                  icon: const Icon(Icons.close, color: AppColors.greyColor),
                  onPressed: _clear,
                ),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.primaryColor),
        ),
      ),
    );
  }
}
