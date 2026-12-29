import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global observer for all Riverpod providers.
/// Logs errors to the console in debug mode and records them in Crashlytics
/// in release builds.
base class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('🔴 [Provider Error] ${context.provider.name ?? context.provider.runtimeType}: $error');
    if (!kDebugMode) {
      try {
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          reason: 'Riverpod provider failure: ${context.provider.name ?? context.provider.runtimeType}',
        );
      } catch (_) {}
    }
  }
}
