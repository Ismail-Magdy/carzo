import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_text_form_field.dart';

/// Small grey label above a form part ("Brand", "Car images", ...).
class SellFormLabel extends StatelessWidget {
  const SellFormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(bottom: 6.h, left: 2.w),
      child: Text(
        text,
        style: AppFonts.font12GreyRegular.copyWith(
          color: AppColors.drawerColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Labelled form field with an SVG icon (Five.pdf).
class SellFormField extends StatelessWidget {
  const SellFormField({
    super.key,
    required this.label,
    required this.hintText,
    required this.iconAsset,
    required this.controller,
    required this.validator,
    this.fieldType = FieldType.normal,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.suffix,
  });

  final String label;
  final String hintText;
  final String iconAsset;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final FieldType fieldType;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          SellFormLabel(label),
          CustomTextFormField(
            controller: controller,
            hintText: hintText,
            fieldType: fieldType,
            validator: validator,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            maxLength: maxLength,
            maxLines: maxLines,
            readOnly: readOnly,
            onTap: onTap,
            suffix: suffix,
            prefix: Padding(
              padding: .symmetric(horizontal: 12.w),
              child: SvgPicture.asset(
                iconAsset,
                width: 20.r,
                height: 20.r,
                colorFilter: const .mode(AppColors.drawerColor, .srcIn),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
