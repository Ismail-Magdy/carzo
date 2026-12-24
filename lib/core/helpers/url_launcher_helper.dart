import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens phone, WhatsApp, e-mail and web/maps links outside the app.
///
/// Every method returns `false` instead of throwing when nothing can handle
/// the link, so callers can show a message.
class UrlLauncherHelper {
  UrlLauncherHelper._();

  /// Opens the dialer with [phoneNumber] filled in.
  static Future<bool> callPhone(String phoneNumber) {
    return _launch(Uri(scheme: 'tel', path: phoneNumber.trim()));
  }

  /// Opens a WhatsApp chat with [phoneNumber].
  static Future<bool> openWhatsApp(String phoneNumber) {
    final number = normalizeWhatsAppNumber(phoneNumber);
    return _launch(Uri.parse('https://wa.me/$number'));
  }

  /// Opens the mail app with [email] as recipient.
  static Future<bool> sendEmail(String email, {String? subject}) {
    return _launch(
      Uri(
        scheme: 'mailto',
        path: email.trim(),
        query: subject == null
            ? null
            : 'subject=${Uri.encodeComponent(subject)}',
      ),
    );
  }

  /// Opens a web link (Google Maps, Facebook, ...) in its app or browser.
  static Future<bool> openUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme) return Future.value(false);
    return _launch(uri);
  }

  /// Converts a local Egyptian number to the international digits-only
  /// format WhatsApp expects: `01119884000` / `+20 111 988 4000` →
  /// `201119884000`. Numbers already in international form are kept.
  @visibleForTesting
  static String normalizeWhatsAppNumber(String phoneNumber) {
    var digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.startsWith('0')) digits = '20${digits.substring(1)}';
    return digits;
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
