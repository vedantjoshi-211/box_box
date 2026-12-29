import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService instance = AdService._internal();
  AdService._internal();

  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoading = false;
  DateTime? _lastInterstitialShown;

  /// Minimum gap between interstitial ads (2 minutes)
  static const _interstitialCooldown = Duration(minutes: 2);

  /// Whether AdMob unit IDs are configured on the current platform.
  static bool get isSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid;
  }

  /// Returns true if enough time has passed since the last interstitial
  bool get canShowInterstitial {
    if (_lastInterstitialShown == null) return true;
    return DateTime.now().difference(_lastInterstitialShown!) >= _interstitialCooldown;
  }

  /// Production Banner Ad Unit ID (returns null on unconfigured platforms like iOS).
  static String? get bannerAdUnitId {
    if (kIsWeb) return null;
    if (Platform.isAndroid) {
      return 'ca-app-pub-6398885444389015/7772130457';
    }
    return null;
  }

  /// Production Interstitial Ad Unit ID (returns null on unconfigured platforms).
  static String? get interstitialAdUnitId {
    if (kIsWeb) return null;
    if (Platform.isAndroid) {
      return 'ca-app-pub-6398885444389015/2467049062';
    }
    return null;
  }

  /// Preloads an interstitial silently in background so it's ready when needed.
  void preloadInterstitialAd() {
    if (!isSupported || _isInterstitialAdLoading || _interstitialAd != null) return;
    loadInterstitialAd(onAdLoaded: () {}, onAdFailedToLoad: () {});
  }

  /// Loads an Interstitial Ad safely.
  void loadInterstitialAd({
    required VoidCallback onAdLoaded,
    required VoidCallback onAdFailedToLoad,
  }) {
    final unitId = interstitialAdUnitId;
    if (unitId == null) {
      onAdFailedToLoad();
      return;
    }
    if (_isInterstitialAdLoading || _interstitialAd != null) {
      if (_interstitialAd != null) onAdLoaded();
      return;
    }
    _isInterstitialAdLoading = true;
    InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('InterstitialAd loaded.');
          _interstitialAd = ad;
          _isInterstitialAdLoading = false;
          onAdLoaded();
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('InterstitialAd failed to load: $error');
          _interstitialAd = null;
          _isInterstitialAdLoading = false;
          onAdFailedToLoad();
        },
      ),
    );
  }

  /// Shows the loaded interstitial if cooldown has passed.
  /// Calls [onAdDismissed] immediately if ad not ready or cooldown active.
  void showInterstitialAd({required VoidCallback onAdDismissed}) {
    if (!isSupported || _interstitialAd == null || !canShowInterstitial) {
      debugPrint(
        'Interstitial skipped: ${!isSupported ? "unsupported platform" : _interstitialAd == null ? "not loaded" : "cooldown active"}',
      );
      onAdDismissed();
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _lastInterstitialShown = DateTime.now();
        debugPrint('InterstitialAd showed fullscreen content.');
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('InterstitialAd dismissed.');
        ad.dispose();
        _interstitialAd = null;
        preloadInterstitialAd();
        onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('InterstitialAd failed to show: $error');
        ad.dispose();
        _interstitialAd = null;
        onAdDismissed();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }
}
