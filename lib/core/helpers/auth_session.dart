import '../networking/dio_factory.dart';
import 'constants.dart';
import 'shared_pref_helper.dart';

/// Whether someone is logged in, and logging out.
class AuthSession {
  AuthSession._();

  /// True when a login token is saved (decides the start screen).
  static Future<bool> isLoggedIn() async =>
      (await SharedPrefHelper.getSecuredString(
        SharedPrefKeys.userToken,
      )).isNotEmpty;

  /// Forgets the token and the user's name, email and id. Favorites and
  /// other app settings on this device are kept.
  static Future<void> logout() async {
    await SharedPrefHelper.clearAllSecuredData();
    for (final key in const [
      SharedPrefKeys.userName,
      SharedPrefKeys.userEmail,
      SharedPrefKeys.appUserId,
    ]) {
      await SharedPrefHelper.removeData(key);
    }
    DioFactory.removeTokenFromHeader();
  }
}
