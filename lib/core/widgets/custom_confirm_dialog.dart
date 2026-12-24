import 'package:carzo/core/themes/app_colors.dart';
import 'package:carzo/core/themes/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../helpers/spacing.dart';

/// Two-button confirmation dialog.
///
/// Used before leaving the app (call, WhatsApp, maps, Facebook: "Cancel" /
/// "Open") and before destructive actions (e.g. "Cancel" / "Delete").
/// Use [CustomConfirmDialog.show], which resolves to `true` only when the
/// user taps the confirm button.
class CustomConfirmDialog extends StatelessWidget {
  final Widget icon;
  final String dialogHeader;
  final String dialogBody;
  final Color dialogColor;
  final String confirmText;
  final Color confirmColor;
  final String cancelText;
  final Color cancelColor;

  const CustomConfirmDialog({
    super.key,
    required this.icon,
    required this.dialogHeader,
    required this.dialogBody,
    this.dialogColor = AppColors.accentColor,
    this.confirmText = "Open",
    this.confirmColor = AppColors.primaryColor,
    this.cancelText = "Cancel",
    this.cancelColor = AppColors.redColor,
  });

  /// Shows the dialog and returns `true` if the user confirmed.
  static Future<bool> show(
    BuildContext context, {
    required Widget icon,
    required String dialogHeader,
    required String dialogBody,
    Color dialogColor = AppColors.accentColor,
    String confirmText = "Open",
    Color confirmColor = AppColors.primaryColor,
    String cancelText = "Cancel",
    Color cancelColor = AppColors.redColor,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => CustomConfirmDialog(
        icon: icon,
        dialogHeader: dialogHeader,
        dialogBody: dialogBody,
        dialogColor: dialogColor,
        confirmText: confirmText,
        confirmColor: confirmColor,
        cancelText: cancelText,
        cancelColor: cancelColor,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: dialogColor,
      shape: RoundedRectangleBorder(borderRadius: .circular(20.r)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: .all(20.r),
        child: Column(
          mainAxisSize: .min,
          children: [
            // Icon
            Container(
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.3),
                shape: .circle,
              ),
              padding: .all(14.r),
              child: SizedBox.square(dimension: 32.r, child: icon),
            ),
            verticalSpace(10),
            // Header
            Text(
              dialogHeader,
              textAlign: .center,
              style: AppFonts.font18DarkBold,
            ),
            verticalSpace(10),
            // Body
            Text(
              dialogBody,
              textAlign: .center,
              style: AppFonts.font15DarkMedium,
            ),
            verticalSpace(20),
            // Buttons
            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    text: cancelText,
                    color: cancelColor,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                horizontalSpace(10),
                Expanded(
                  child: _DialogButton(
                    text: confirmText,
                    color: confirmColor,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.text,
    required this.color,
    required this.onPressed,
  });

  final String text;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: color,
        padding: .symmetric(vertical: 12.r),
        shape: RoundedRectangleBorder(borderRadius: .circular(10)),
      ),
      child: Text(
        text,
        style: AppFonts.font15DarkMedium.copyWith(color: AppColors.whiteColor),
      ),
    );
  }
}
