import 'package:aarongonzales01/firebase_options.dart';
import 'package:aarongonzales01/loading.dart';
import 'package:auto_animated/auto_animated.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '/helpers/all_routes.dart';
import 'helpers/device_identity.dart';
import 'helpers/di.dart';
import 'helpers/language.dart';
import 'helpers/navigation_service.dart';
import 'helpers/push_notifications.dart';
import 'helpers/register_provider.dart';
import 'networks/dio/dio.dart';
import 'networks/endpoints.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final family in [
      'Inter',
      'Montserrat',
      'Poppins',
      'Righteous',
      'Roboto',
      'Urbanist',
    ]) {
      final license = family == 'Roboto' ? 'LICENSE' : 'OFL';
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString('assets/fonts/$family-$license.txt'));
    }
  });
  final apiUri = Uri.tryParse(url);
  if (apiUri == null ||
      apiUri.host.isEmpty ||
      (apiUri.scheme != 'https' && (kReleaseMode || apiUri.scheme != 'http'))) {
    throw StateError('Set RACE_REALM_API_URL to a valid API URL.');
  }

  final firebaseOptions = firebaseOptionsFromEnvironment();
  if (firebaseOptions != null) {
    await Firebase.initializeApp(options: firebaseOptions);
  } else {
    // Fall back to the platform file (google-services.json or
    // GoogleService-Info.plist). Without one the app runs with push off.
    try {
      await Firebase.initializeApp();
    } catch (_) {
      debugPrint('Firebase is not configured; push notifications are off.');
    }
  }
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await GetStorage.init();
  diSetup();
  await DeviceIdentity.load();
  // initiInternetChecker();
  DioSingleton.instance.create();
  await PushNotifications.start();

  // Set status bar color
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(
    const MyApp(),
    // DevicePreview(
    //   enabled: true, // Set to false to disable device preview
    //   builder: (context) => const MyApp(), // Your app widget
    // ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // rotation();
    // setInitValue();
    return MultiProvider(
      providers: providers,
      child: AnimateIfVisibleWrapper(
        showItemInterval: const Duration(milliseconds: 150),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return const UtillScreenMobile();
          },
        ),
      ),
    );
  }
}

class UtillScreenMobile extends StatelessWidget {
  const UtillScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(412, 827),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return GetMaterialApp(
          showPerformanceOverlay: false,
          theme: ThemeData(
            scaffoldBackgroundColor: Colors.black,
            canvasColor: Colors.black,
            useMaterial3: false,
          ),
          debugShowCheckedModeBanner: false,
          translations: LocalString(),
          builder: (context, widget) {
            return MediaQuery(data: MediaQuery.of(context), child: widget!);
          },
          navigatorKey: NavigationService.navigatorKey,
          onGenerateRoute: RouteGenerator.generateRoute,
          home: const Loading(),
        );
      },
    );
  }
}
