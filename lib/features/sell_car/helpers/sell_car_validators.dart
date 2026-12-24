import 'package:carzo/core/helpers/app_regex.dart';

/// Field checks of the Sell Personal Car form. Each returns the error
/// shown under the field, or null when the value is fine.
class SellCarValidators {
  SellCarValidators._();

  /// Oldest manufacture year accepted.
  static const int minYear = 1950;

  static String? Function(String?) required(String message) =>
      (value) => (value?.trim() ?? "").isEmpty ? message : null;

  static String? year(String? value, {DateTime? now}) {
    final year = int.tryParse(value?.trim() ?? "");
    final maxYear = (now ?? DateTime.now()).year + 1;
    if (year == null || year < minYear || year > maxYear) {
      return "Please enter a year between $minYear and $maxYear.";
    }
    return null;
  }

  static String? kilometers(String? value) {
    final km = int.tryParse(value?.trim() ?? "");
    if (km == null || km < 0) return "Please enter the kilometers driven.";
    return null;
  }

  static String? price(String? value) {
    final price = int.tryParse(value?.trim() ?? "");
    if (price == null || price <= 0) return "Please enter a valid price.";
    return null;
  }

  static String? phone(String? value) {
    final phone = value?.trim() ?? "";
    if (!AppRegex.isPhoneNumberValid(phone)) {
      return "Please enter a valid phone number.";
    }
    return null;
  }
}
