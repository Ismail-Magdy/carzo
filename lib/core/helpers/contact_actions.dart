import 'package:carzo/core/helpers/url_launcher_helper.dart';
import 'package:carzo/core/themes/app_colors.dart';
import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

/// Contact actions shared by Car Details, Car Showrooms and the service
/// companies: confirm with [CustomConfirmDialog], then open the link with
/// [UrlLauncherHelper], and tell the user if nothing could open it.
class ContactActions {
  ContactActions._();

  /// [header] is "Hotline" for companies that list one.
  static Future<void> callPhone(
    BuildContext context,
    String phoneNumber, {
    String header = "Phone Number",
  }) {
    return _confirmAndLaunch(
      context,
      iconAsset: "assets/svgs/call.svg",
      header: header,
      body: UrlLauncherHelper.normalizeLocalNumber(phoneNumber),
      launch: () => UrlLauncherHelper.callPhone(phoneNumber),
    );
  }

  static Future<void> openWhatsApp(BuildContext context, String phoneNumber) {
    return _confirmAndLaunch(
      context,
      iconAsset: "assets/svgs/Whatsapp.svg",
      header: "WhatsApp",
      body: UrlLauncherHelper.normalizeLocalNumber(phoneNumber),
      launch: () => UrlLauncherHelper.openWhatsApp(phoneNumber),
    );
  }

  /// [header] is "Address" on Car Details and "Location" on showrooms and
  /// companies, as in the design.
  static Future<void> openLocation(
    BuildContext context,
    String locationUrl, {
    String header = "Address",
  }) {
    return _confirmAndLaunch(
      context,
      iconAsset: "assets/svgs/location.svg",
      header: header,
      body: locationUrl,
      launch: () => UrlLauncherHelper.openUrl(locationUrl),
    );
  }

  static Future<void> openFacebook(BuildContext context, String pageUrl) {
    return _confirmAndLaunch(
      context,
      iconAsset: "assets/svgs/face_book.svg",
      header: "Facebook",
      body: pageUrl,
      launch: () => UrlLauncherHelper.openUrl(pageUrl),
    );
  }

  static Future<void> _confirmAndLaunch(
    BuildContext context, {
    required String iconAsset,
    required String header,
    required String body,
    required Future<bool> Function() launch,
  }) async {
    final confirmed = await CustomConfirmDialog.show(
      context,
      icon: SvgPicture.asset(
        iconAsset,
        colorFilter: const .mode(AppColors.whiteColor, .srcIn),
      ),
      dialogHeader: header,
      dialogBody: body,
    );
    if (!confirmed) return;

    final opened = await launch();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't open $header on this device.")),
      );
    }
  }
}
