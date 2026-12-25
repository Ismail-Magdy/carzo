import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'url_launcher_helper.dart';

/// Support contacts used by the Chat tab and the profile.
class SupportContacts {
  SupportContacts._();

  /// Customer service address used by the Chat tab and the profile.
  static const String customerServiceEmail = "ismailmagdy920@gmail.com";

  /// Placeholder: replace with the real link where Carzo can be downloaded.
  static const String appLink = "https://example.com/carzo";

  /// Text shared by Invite Friends (as in the design's share sheet).
  static const String inviteText = "Carzo App Link: $appLink";

  /// Opens the system share sheet with the app link.
  static Future<void> inviteFriends() =>
      SharePlus.instance.share(ShareParams(text: inviteText));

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
