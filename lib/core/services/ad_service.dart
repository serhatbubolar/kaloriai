import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();

  AdService._();

  bool _isInitialized = false;

  // ======================================================================
  // REKLAM ID YAPILANDIRMASI
  //
  // Production'a geçerken:
  // 1. AdMob panelinden ad unit ID'lerinizi oluşturun
  // 2. Aşağıdaki _prod... değişkenlerini gerçek ID'lerle değiştirin
  // 3. AndroidManifest.xml'deki AdMob App ID'yi güncelleyin
  // 4. iOS Info.plist'teki GADApplicationIdentifier'ı güncelleyin
  // ======================================================================

  // --- Production Ad Unit IDs (AdMob panelinden alınacak) ---
  static const String _prodBannerAndroid =
      'ca-app-pub-8603123238466476/5104111579';
  static const String _prodBannerIos = 'ca-app-pub-8603123238466476/5104111579';
  static const String _prodInterstitialAndroid =
      'ca-app-pub-8603123238466476/4222052971';
  static const String _prodInterstitialIos =
      'ca-app-pub-8603123238466476/4222052971';
  static const String _prodRewardedAndroid =
      'ca-app-pub-8603123238466476/5670866012';
  static const String _prodRewardedIos =
      'ca-app-pub-8603123238466476/5670866012';

  // --- Test Ad Unit IDs (Google'ın resmi test ID'leri) ---
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _testRewardedIos =
      'ca-app-pub-3940256099942544/1712485313';

  /// Debug modda test ID, release modda production ID döner
  static String get _bannerAdUnitId {
    if (kDebugMode) {
      return Platform.isAndroid ? _testBannerAndroid : _testBannerIos;
    }
    return Platform.isAndroid ? _prodBannerAndroid : _prodBannerIos;
  }

  static String get _interstitialAdUnitId {
    if (kDebugMode) {
      return Platform.isAndroid
          ? _testInterstitialAndroid
          : _testInterstitialIos;
    }
    return Platform.isAndroid ? _prodInterstitialAndroid : _prodInterstitialIos;
  }

  static String get _rewardedAdUnitId {
    if (kDebugMode) {
      return Platform.isAndroid ? _testRewardedAndroid : _testRewardedIos;
    }
    return Platform.isAndroid ? _prodRewardedAndroid : _prodRewardedIos;
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      if (kDebugMode) {
        debugPrint(
          'AdMob başarıyla başlatıldı (${kDebugMode ? "TEST" : "PROD"} mod)',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdMob başlatma hatası: $e');
      }
    }
  }

  String get bannerAdUnitId => _bannerAdUnitId;
  String get interstitialAdUnitId => _interstitialAdUnitId;
  String get rewardedAdUnitId => _rewardedAdUnitId;
}

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    try {
      _bannerAd = BannerAd(
        adUnitId: AdService.instance.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted && _bannerAd == ad) {
              setState(() {
                _isLoaded = true;
              });
            }
          },
          onAdFailedToLoad: (ad, error) {
            if (kDebugMode && error.code != 0) {
              debugPrint('Banner reklam yüklenemedi: ${error.code}');
            }
            if (mounted && _bannerAd == ad) {
              ad.dispose();
              _bannerAd = null;
            }
          },
          onAdOpened: (_) {},
          onAdClosed: (_) {},
        ),
      );
      _bannerAd?.load();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Banner reklam oluşturma hatası: $e');
      }
    }
  }

  @override
  void dispose() {
    try {
      _bannerAd?.dispose();
      _bannerAd = null;
    } catch (e) {
      // Dispose hatası kritik değil
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}

class InterstitialAdManager {
  InterstitialAd? _interstitialAd;
  bool _isLoading = false;

  Future<void> loadInterstitial() async {
    if (_isLoading || _interstitialAd != null) return;

    _isLoading = true;

    try {
      await InterstitialAd.load(
        adUnitId: AdService.instance.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (_isLoading) {
              _interstitialAd = ad;
              _isLoading = false;
              _setFullScreenContentCallback();
            } else {
              ad.dispose();
            }
          },
          onAdFailedToLoad: (error) {
            if (kDebugMode && error.code != 0) {
              debugPrint('Interstitial reklam yüklenemedi: ${error.code}');
            }
            _isLoading = false;
          },
        ),
      );
    } catch (e) {
      _isLoading = false;
    }
  }

  void _setFullScreenContentCallback() {
    if (_interstitialAd == null) return;

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        try {
          ad.dispose();
        } catch (e) {
          // Dispose hatası kritik değil
        }
        _interstitialAd = null;
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        try {
          ad.dispose();
        } catch (e) {
          // Dispose hatası kritik değil
        }
        _interstitialAd = null;
        loadInterstitial();
      },
      onAdShowedFullScreenContent: (_) {},
    );
  }

  Future<void> show() async {
    if (_interstitialAd != null) {
      try {
        await _interstitialAd!.show();
      } catch (e) {
        _interstitialAd = null;
        loadInterstitial();
      }
    } else {
      await loadInterstitial();
    }
  }

  void dispose() {
    try {
      _interstitialAd?.dispose();
    } catch (e) {
      // Dispose hatası kritik değil
    }
    _interstitialAd = null;
    _isLoading = false;
  }
}

/// Ödüllü reklam yöneticisi - Puan kazanmak için
class RewardedAdManager {
  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  Future<void> loadRewardedAd() async {
    if (_isLoading || _rewardedAd != null) return;

    _isLoading = true;

    try {
      await RewardedAd.load(
        adUnitId: AdService.instance.rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (_isLoading) {
              _rewardedAd = ad;
              _isLoading = false;
            } else {
              ad.dispose();
            }
          },
          onAdFailedToLoad: (error) {
            if (kDebugMode && error.code != 0) {
              debugPrint('Rewarded reklam yüklenemedi: ${error.code}');
            }
            _isLoading = false;
          },
        ),
      );
    } catch (e) {
      _isLoading = false;
    }
  }

  /// Ödüllü reklam göster, callback ile ödül ver
  /// [onRewarded] reklam başarıyla izlendiğinde çağrılır
  Future<bool> show({required VoidCallback onRewarded}) async {
    if (_rewardedAd == null) {
      await loadRewardedAd();
      await Future.delayed(const Duration(milliseconds: 500));
      if (_rewardedAd == null) return false;
    }

    bool rewarded = false;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
        if (rewarded) {
          onRewarded();
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
    );

    try {
      await _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          rewarded = true;
        },
      );
      return true;
    } catch (e) {
      _rewardedAd = null;
      loadRewardedAd();
      return false;
    }
  }

  bool get isLoaded => _rewardedAd != null;

  void dispose() {
    try {
      _rewardedAd?.dispose();
    } catch (e) {
      // Dispose hatası kritik değil
    }
    _rewardedAd = null;
    _isLoading = false;
  }
}
