import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  
  AdService._();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // Test Ad Unit IDs (replace with your actual Ad Unit IDs for production)
  static String get _rewardedAdUnitId {
    if (kDebugMode) {
      return Platform.isAndroid 
        ? 'ca-app-pub-3940256099942544/5224354917'  // Test rewarded ad unit ID for Android
        : 'ca-app-pub-3940256099942544/1712485313'; // Test rewarded ad unit ID for iOS
    } else {
      return Platform.isAndroid
        ? 'YOUR_ANDROID_REWARDED_AD_UNIT_ID'       // Replace with your actual Android ad unit ID
        : 'YOUR_IOS_REWARDED_AD_UNIT_ID';         // Replace with your actual iOS ad unit ID
    }
  }

  RewardedAd? _rewardedAd;
  bool _isRewardedAdReady = false;
  Completer<bool>? _adCompleter;

  /// Initialize the Mobile Ads SDK
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      debugPrint('✅ AdMob SDK initialized successfully');
      
      // Pre-load the first rewarded ad
      await _loadRewardedAd();
    } catch (e) {
      debugPrint('❌ Failed to initialize AdMob SDK: $e');
      _isInitialized = false;
    }
  }

  /// Load a rewarded ad
  Future<void> _loadRewardedAd() async {
    if (!_isInitialized) {
      debugPrint('❌ AdMob SDK not initialized. Call initialize() first.');
      return;
    }

    try {
      await RewardedAd.load(
        adUnitId: _rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            debugPrint('✅ Rewarded ad loaded successfully');
            _rewardedAd = ad;
            _isRewardedAdReady = true;
            
            // Set up ad callbacks
            _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (RewardedAd ad) {
                debugPrint('📱 Rewarded ad dismissed');
                ad.dispose();
                _rewardedAd = null;
                _isRewardedAdReady = false;
                
                // Pre-load next ad
                _loadRewardedAd();
              },
              onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
                debugPrint('❌ Rewarded ad failed to show: $error');
                ad.dispose();
                _rewardedAd = null;
                _isRewardedAdReady = false;
                _adCompleter?.complete(false);
                
                // Pre-load next ad
                _loadRewardedAd();
              },
            );
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('❌ Rewarded ad failed to load: $error');
            _isRewardedAdReady = false;
            _rewardedAd = null;
          },
        ),
      );
    } catch (e) {
      debugPrint('❌ Error loading rewarded ad: $e');
      _isRewardedAdReady = false;
    }
  }

  /// Show rewarded ad and return true if user watched it completely
  Future<bool> showRewardedAd() async {
    if (!_isInitialized) {
      debugPrint('❌ AdMob SDK not initialized');
      return false;
    }

    if (!_isRewardedAdReady || _rewardedAd == null) {
      debugPrint('❌ Rewarded ad not ready');
      // Try to load ad if not ready
      await _loadRewardedAd();
      
      // If still not ready, return false
      if (!_isRewardedAdReady || _rewardedAd == null) {
        return false;
      }
    }

    _adCompleter = Completer<bool>();

    try {
      await _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          debugPrint('🎉 User earned reward: ${reward.amount} ${reward.type}');
          _adCompleter?.complete(true);
        },
      );

      return await _adCompleter!.future;
    } catch (e) {
      debugPrint('❌ Error showing rewarded ad: $e');
      _adCompleter?.complete(false);
      return false;
    }
  }

  /// Check if rewarded ad is available
  bool get isRewardedAdReady => _isRewardedAdReady && _rewardedAd != null;

  /// Dispose of resources
  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isRewardedAdReady = false;
    _isInitialized = false;
  }

  /// Get test device IDs for development (optional)
  static List<String> get testDeviceIds => [
    // Add your test device IDs here during development
    // You can find your device ID in the AdMob logs
  ];
}
