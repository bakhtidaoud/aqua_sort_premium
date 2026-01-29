import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static const bool enabled = false; // Set to false for testing
  static final bool _testMode = true;

  static String get bannerAdUnitId {
    if (_testMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    // Replace with real IDs for production
    return '';
  }

  static String get interstitialAdUnitId {
    if (_testMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712'
          : 'ca-app-pub-3940256099942544/4411468910';
    }
    // Replace with real IDs for production
    return '';
  }

  static InterstitialAd? _interstitialAd;
  static int _numLevelCompleted = 0;

  static void loadInterstitialAd() {
    if (!enabled) return;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  static void showInterstitialAdIfReady() {
    if (!enabled) return;
    _numLevelCompleted++;
    if (_numLevelCompleted % 3 == 0) {
      if (_interstitialAd != null) {
        _interstitialAd!.show();
        _interstitialAd = null;
        loadInterstitialAd(); // Load next one
      } else {
        loadInterstitialAd(); // Try loading if it wasn't ready
      }
    }
  }
}
