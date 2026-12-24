import 'package:flutter/material.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_alert_dialog.dart';
import '../../../../core/widgets/loading_indicator.dart';

/// Dialogs of the Sell Car flow (Five.pdf).
class SellCarDialogs {
  SellCarDialogs._();

  /// Teal note shown for New Car and Used Car: dealers only.
  static Future<void> showImportantNote(BuildContext context, String kind) {
    return showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        dialogColor: AppColors.accentColor,
        foregroundColor: AppColors.primaryColor,
        dialogIcon: Icons.back_hand_outlined,
        dialogHeader: "Important Note.",
        dialogBody:
            "Selling a $kind car is only available through official car "
            "showrooms. If you want to sell your vehicle, please visit the "
            "Sell Personal Car page.",
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  static Future<void> showFailure(BuildContext context, String message) {
    return showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        dialogColor: AppColors.redColor,
        dialogIcon: Icons.error,
        dialogHeader: "Sell Car Failed",
        dialogBody: message,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  static Future<void> showSuccess(BuildContext context) {
    return showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        dialogColor: AppColors.primaryColor,
        dialogIcon: Icons.check_circle_rounded,
        dialogHeader: "Sell Car Success",
        dialogBody: "Congratulations, your car has been sold successfully!",
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  /// Non-dismissible spinner; the caller pops it when the upload ends.
  static void showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.3),
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: LoadingIndicator()),
      ),
    );
  }
}
