import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '/helpers/di.dart';
import '../../constants/app_constants.dart';
import '../endpoints.dart';
import '/helpers/device_identity.dart';
import '/helpers/session.dart';

final class DioSingleton {
  static final DioSingleton _singleton = DioSingleton._internal();
  static CancelToken cancelToken = CancelToken();
  DioSingleton._internal();

  static DioSingleton get instance => _singleton;

  late Dio dio;

  void create() {
    BaseOptions options = BaseOptions(
      baseUrl: url,
      connectTimeout: const Duration(milliseconds: 100000),
      receiveTimeout: const Duration(milliseconds: 100000),
      headers: {
        NetworkConstants.ACCEPT: NetworkConstants.ACCEPT_TYPE,
        NetworkConstants.ACCEPT_LANGUAGE: appData.read(kKeyCountryCode) ?? "en",
        NetworkConstants.APP_KEY: NetworkConstants.APP_KEY_VALUE,
        ...DeviceIdentity.headers,
      },
    );
    dio = Dio(options)..interceptors.add(TokenRefreshInterceptor());
  }

  void update(String auth) {
    if (kDebugMode) {
      print("Dio update");
    }
    BaseOptions options = BaseOptions(
      baseUrl: url,
      responseType: ResponseType.json,
      headers: {
        NetworkConstants.ACCEPT: NetworkConstants.ACCEPT_TYPE,
        NetworkConstants.ACCEPT_LANGUAGE: appData.read(kKeyLanguage) ?? "en",
        NetworkConstants.APP_KEY: NetworkConstants.APP_KEY_VALUE,
        ...DeviceIdentity.headers,
        NetworkConstants.AUTHORIZATION: "Bearer $auth",
      },
      connectTimeout: const Duration(milliseconds: 100000),
      receiveTimeout: const Duration(milliseconds: 100000),
    );
    dio = Dio(options)..interceptors.add(TokenRefreshInterceptor());
  }

  void updateLanguage(String countryCode) {
    if (kDebugMode) {
      print("Dio update $countryCode");
    }
    BaseOptions options = BaseOptions(
      baseUrl: url,
      responseType: ResponseType.json,
      headers: {
        NetworkConstants.ACCEPT: NetworkConstants.ACCEPT_TYPE,
        NetworkConstants.ACCEPT_LANGUAGE: countryCode,
        NetworkConstants.APP_KEY: NetworkConstants.APP_KEY_VALUE,
        ...DeviceIdentity.headers,
        NetworkConstants.AUTHORIZATION:
            "Bearer ${appData.read(kKeyAccessToken)} ",
      },
      connectTimeout: const Duration(milliseconds: 100000),
      receiveTimeout: const Duration(milliseconds: 100000),
    );
    dio = Dio(options)..interceptors.add(TokenRefreshInterceptor());
  }
}

/// Refreshes an expired access token once and retries the request.
///
/// [QueuedInterceptor] handles failed requests one at a time, so a burst of
/// 401s triggers a single refresh. The server rotates the refresh token on
/// every refresh, so a second parallel refresh would fail and sign the user
/// out. Requests that failed with the old token are retried with the token
/// the first refresh produced.
class TokenRefreshInterceptor extends QueuedInterceptor {
  TokenRefreshInterceptor({
    void Function()? onSessionExpired,
    Dio Function()? plainClient,
  }) : _onSessionExpired = onSessionExpired ?? Session.expire,
       _plainClient = plainClient ?? (() => Dio(BaseOptions(baseUrl: url)));

  static const _retriedKey = 'race_realm_retried_after_refresh';

  final void Function() _onSessionExpired;

  /// Client without this interceptor, for the refresh call and the retry.
  final Dio Function() _plainClient;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final refreshToken = (appData.read(kKeyRefreshToken) ?? '').toString();

    // Not signed in (e.g. wrong password on login), the refresh call itself,
    // or a request already retried: report the original error.
    if (err.response?.statusCode != 401 ||
        refreshToken.isEmpty ||
        request.extra[_retriedKey] == true ||
        request.path.endsWith(Endpoints.refreshToken())) {
      return handler.next(err);
    }

    final storedToken = (appData.read(kKeyAccessToken) ?? '').toString();
    final sentToken = (request.headers[NetworkConstants.AUTHORIZATION] ?? '')
        .toString()
        .replaceFirst('Bearer', '')
        .trim();

    String? token;
    if (storedToken.isNotEmpty && storedToken != sentToken) {
      token = storedToken; // An earlier request in the queue refreshed it.
    } else {
      final result = await _refresh(refreshToken);
      if (result == _RefreshResult.offline) return handler.next(err);
      if (result == _RefreshResult.rejected) {
        _onSessionExpired();
        return handler.next(err);
      }
      token = appData.read(kKeyAccessToken).toString();
    }

    request.headers[NetworkConstants.AUTHORIZATION] = 'Bearer $token';
    request.extra[_retriedKey] = true;
    try {
      // A plain client: retrying through this queued interceptor would wait
      // on the request currently being handled.
      handler.resolve(await _plainClient().fetch(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<_RefreshResult> _refresh(String refreshToken) async {
    try {
      final response = await _plainClient().post(
        Endpoints.refreshToken(),
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {
            NetworkConstants.ACCEPT: NetworkConstants.ACCEPT_TYPE,
            NetworkConstants.APP_KEY: NetworkConstants.APP_KEY_VALUE,
            ...DeviceIdentity.headers,
          },
        ),
      );

      final data = response.data is Map ? response.data['data'] : null;
      final access = data is Map ? (data['access_token'] ?? '').toString() : '';
      final refresh = data is Map
          ? (data['refresh_token'] ?? '').toString()
          : '';
      if (access.isEmpty) return _RefreshResult.rejected;

      appData.write(kKeyAccessToken, access);
      if (refresh.isNotEmpty) appData.write(kKeyRefreshToken, refresh);
      _updateSharedClientToken(access);
      return _RefreshResult.refreshed;
    } on DioException catch (e) {
      // No reply (offline, timeout): keep the session and let the caller
      // show its usual connection error.
      if (e.response == null) return _RefreshResult.offline;
      return _RefreshResult.rejected;
    }
  }
}

enum _RefreshResult { refreshed, rejected, offline }

void _updateSharedClientToken(String accessToken) {
  try {
    DioSingleton.instance.dio.options.headers[NetworkConstants.AUTHORIZATION] =
        'Bearer $accessToken';
  } on Error {
    // The shared client is not created yet (e.g. in tests); it reads the
    // stored token when it is.
  }
}

Future<Response> postHttp(String path, [dynamic data]) => DioSingleton
    .instance
    .dio
    .post(path, data: data, cancelToken: DioSingleton.cancelToken);

Future<Response> putHttp(String path, [dynamic data]) => DioSingleton
    .instance
    .dio
    .put(path, data: data, cancelToken: DioSingleton.cancelToken);

Future<Response> getHttp(String path, [dynamic data]) =>
    DioSingleton.instance.dio.get(path, cancelToken: DioSingleton.cancelToken);

Future<Response> deleteHttp(String path, [dynamic data]) => DioSingleton
    .instance
    .dio
    .delete(path, data: data, cancelToken: DioSingleton.cancelToken);
