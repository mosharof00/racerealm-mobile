import 'dart:convert';
import 'dart:io';

import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

/// Fake server. Protected requests succeed only with the current access
/// token; the refresh endpoint rotates both tokens like the real backend.
class FakeServer implements HttpClientAdapter {
  String accessToken = 'access-1';
  String refreshToken = 'refresh-1';
  int refreshCalls = 0;
  bool refreshOffline = false;
  final List<String> protectedAuthHeaders = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));

    if (options.path.endsWith('/auth/refresh')) {
      refreshCalls++;
      if (refreshOffline) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        );
      }
      final sent = (options.data as Map)['refresh_token'];
      if (sent != refreshToken) return _json(401, {'message': 'Invalid'});
      accessToken = 'access-${refreshCalls + 1}';
      refreshToken = 'refresh-${refreshCalls + 1}';
      return _json(200, {
        'data': {'access_token': accessToken, 'refresh_token': refreshToken},
      });
    }

    final auth = options.headers['Authorization']?.toString() ?? '';
    protectedAuthHeaders.add(auth);
    if (auth != 'Bearer $accessToken') {
      return _json(401, {'message': 'Unauthenticated'});
    }
    return _json(200, {'ok': true, 'path': options.path});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late Dio client;
  late int expiredCalls;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('race_realm_storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
    if (!locator.isRegistered<GetStorage>()) {
      locator.registerSingleton<GetStorage>(GetStorage());
    }
  });

  setUp(() {
    server = FakeServer();
    expiredCalls = 0;
    Dio plain() =>
        Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = server;
    client = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = server
      ..interceptors.add(
        TokenRefreshInterceptor(
          onSessionExpired: () => expiredCalls++,
          plainClient: plain,
        ),
      );

    // The app holds an access token the server no longer accepts.
    appData.write(kKeyAccessToken, 'expired');
    appData.write(kKeyRefreshToken, 'refresh-1');
    client.options.headers['Authorization'] = 'Bearer expired';
  });

  test('a burst of expired requests refreshes once and all succeed', () async {
    final responses = await Future.wait([
      client.get('/a'),
      client.get('/b'),
      client.get('/c'),
    ]);

    expect(responses.map((r) => r.statusCode), [200, 200, 200]);
    expect(server.refreshCalls, 1);
    expect(appData.read(kKeyAccessToken), 'access-2');
    expect(appData.read(kKeyRefreshToken), 'refresh-2');
    expect(expiredCalls, 0);
  });

  test('a rejected refresh token ends the session', () async {
    appData.write(kKeyRefreshToken, 'revoked');

    await expectLater(
      client.get('/a'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(expiredCalls, 1);
  });

  test(
    'losing the connection during refresh keeps the user signed in',
    () async {
      server.refreshOffline = true;

      await expectLater(client.get('/a'), throwsA(isA<DioException>()));
      expect(expiredCalls, 0);
      expect(appData.read(kKeyRefreshToken), 'refresh-1');
    },
  );

  test('a 401 while signed out is reported without a refresh', () async {
    appData.write(kKeyRefreshToken, '');

    await expectLater(client.get('/a'), throwsA(isA<DioException>()));
    expect(server.refreshCalls, 0);
    expect(expiredCalls, 0);
  });
}
