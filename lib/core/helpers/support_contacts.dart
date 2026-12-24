import 'package:flutter/material.dart';

import 'url_launcher_helper.dart';

/// Support contacts used by the Chat tab and the profile.
class SupportContacts {
  SupportContacts._();

  /// Placeholder: replace with Carzo's real customer service address.
  static const String customerServiceEmail = "support@example.com";

  /// Opens the email app addressed to customer service; tells the user
  /// when no email app can open it.
  static Future<void> emailCustomerService(BuildContext context) async {
    final opened = await UrlLauncherHelper.sendEmail(
      customerServiceEmail,
      subject: "Carzo support",
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No email app found on this device.")),
      );
    }
  }
}
