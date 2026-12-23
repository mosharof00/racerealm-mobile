import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/push_notifications.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';

/// The one place that ends a signed-in session on this device.
final class Session {
  Session._();

  static bool _ending = false;

  /// Removes the stored tokens and role, and drops the Authorization header
  /// so no later request is sent with the old token.
  static void clear() {
    appData.write(kKeyIsLoggedIn, false);
    appData.write(kKeyAccessToken, '');
    appData.write(kKeyRefreshToken, '');
    appData.write(kKeyIsProfileSelected, false);
    appData.write(kKeyUserRole, '');
    DioSingleton.instance.create();
    PushNotifications.onSignedOut();
  }

  /// Clears the session and returns to the login screen with an empty back
  /// stack, so Back cannot reopen signed-in screens.
  static void end() {
    clear();
    NavigationService.navigateToUntilReplacement(Routes.loginScreen);
  }

  /// Called when the server rejects the refresh token. Several failing
  /// requests can report this at once; the user is told only once.
  static void expire() {
    if (_ending) return;
    _ending = true;
    end();
    ToastUtil.showShortToast('Your session has expired. Please sign in again.');
    Future<void>.delayed(const Duration(seconds: 2), () => _ending = false);
  }
}
