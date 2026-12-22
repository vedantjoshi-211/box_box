import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/network/api_config.dart';
import 'core/caching/cache_service.dart';
import 'core/sync/sync_manager.dart';

import 'core/utils/riverpod_observer.dart';
import 'firebase_options.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart'; 
import 'services/notification_service.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Global navigator key — used by NotificationService for deep link navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Firebase Analytics instance
final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

/// App flavor - set via --dart-define=FLAVOR=dev|staging|prod
const String appFlavor = String.fromEnvironment('FLAVOR', defaultValue: 'prod');

/// Base URL for News/Notifications Admin API - override via --dart-define=API_BASE_URL=...
const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  // Only override ApiConfig when API_BASE_URL is explicitly provided
  if (apiBaseUrl.isNotEmpty) {
    ApiConfig.setBaseUrl(apiBaseUrl);
  }

  // Initialize Drift SQLite offline-first database, seed 2027 data & background sync
  try {
    await SyncManager.instance.initialize();
  } catch (e) {
    debugPrint('⚠️ SyncManager init error: $e');
  }

  // Keep legacy Hive cache initialized cleanly for compatibility
  try {
    await CacheService.instance.initialize();
  } catch (e) {
    debugPrint('⚠️ CacheService init error: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Enable Crashlytics
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('Flutter Error: ${details.exception}');
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('Async Error: $error');
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    
    // Set Crashlytics collection enabled
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    
    // Set flavor for Crashlytics
    await FirebaseCrashlytics.instance.setCustomKey('flavor', appFlavor);
    
  } catch (e) {
    debugPrint('⚠️ Firebase init error: $e');
  }

  // Initialize AdMob
  MobileAds.instance.initialize();

  // Lock to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent system bars
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlayStyle);

  // Mount UI immediately (prevents black screen on startup)
  runApp(const ProviderScope(
    observers: [AppProviderObserver()],
    child: BoxBoxApp(),
  ));

  // Initialize FCM notification service in background
  NotificationService.instance.initialize(navigatorKey).catchError((e) {
    debugPrint('⚠️ NotificationService init warning: $e');
  });

}

class BoxBoxApp extends StatelessWidget {
  const BoxBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Show flavor banner in non-prod builds
    final showFlavorBanner = appFlavor != 'prod';
    
    return MaterialApp(
      title: appFlavor == 'prod' ? 'BOX BOX' : 'BOX BOX $appFlavor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      navigatorKey: navigatorKey,
      // Named routes for deep link navigation from notifications
      routes: {
        '/home': (context) => const HomeScreen(),
      },
      home: showFlavorBanner
          ? Banner(
              location: BannerLocation.topStart,
              message: appFlavor.toUpperCase(),
              color: appFlavor == 'dev' ? Colors.blue : Colors.orange,
              child: const SplashScreen(),
            )
          : const SplashScreen(),
    );
  }
}