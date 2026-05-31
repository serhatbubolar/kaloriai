import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../l10n/app_localizations.dart';
import '../presentation/subscription_page.dart';

class EarnCreditsPage extends ConsumerStatefulWidget {
  const EarnCreditsPage({super.key});

  @override
  ConsumerState<EarnCreditsPage> createState() => _EarnCreditsPageState();
}

class _EarnCreditsPageState extends ConsumerState<EarnCreditsPage> {
  final _interstitialAdManager = InterstitialAdManager();
  final _subscriptionService = SubscriptionService();
  bool _isLoading = false;
  int _remainingHours = 0;
  int _remainingMinutes = 0;
  bool _canWatch = true;

  @override
  void initState() {
    super.initState();
    _interstitialAdManager.loadInterstitial();
    _checkAdAvailability();
    // Her dakika kontrol et
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(minutes: 1), () {
      if (mounted) {
        _checkAdAvailability();
        _startTimer();
      }
    });
  }

  Future<void> _checkAdAvailability() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final canWatch = await _subscriptionService.canWatchAd(user.uid);
    final remainingHours = await _subscriptionService.getRemainingHours(
      user.uid,
    );
    final remainingMinutes = await _subscriptionService.getRemainingMinutes(
      user.uid,
    );

    if (mounted) {
      setState(() {
        _canWatch = canWatch;
        _remainingHours = remainingHours;
        _remainingMinutes = remainingMinutes;
      });
    }
  }

  @override
  void dispose() {
    _interstitialAdManager.dispose();
    super.dispose();
  }

  Future<void> _watchAd() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final service = SubscriptionService();

    // 24 saat kontrolü
    final canWatch = await service.canWatchAd(user.uid);
    if (!canWatch) {
      final remainingHours = await service.getRemainingHours(user.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.cannotWatchAdNow(remainingHours),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Reklamı göster
      await _interstitialAdManager.show();

      // Reklam izlendikten sonra hakları ekle
      await service.earnCreditsFromAd(user.uid);

      // Provider'ları yenile
      ref.invalidate(creditsProvider(user.uid));

      // Cooldown'u güncelle
      await _checkAdAvailability();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.earnedCredits),
            backgroundColor: const Color(0xFF3A8D72),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
      // Yeni reklam yükle
      _interstitialAdManager.loadInterstitial();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.needLogin)),
      );
    }

    final creditsAsync = ref.watch(creditsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.earnCredits)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.video_library, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.watchAdEarnCredits,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.earnCreditsPerAd,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          creditsAsync.when(
            data: (credits) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2530),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.currentCredits,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _CreditDisplay(
                          icon: Icons.restaurant_menu,
                          label: AppLocalizations.of(context)!.mealCredit,
                          count: credits.mealCredits,
                          color: const Color(0xFF3B6FB6),
                        ),
                        _CreditDisplay(
                          icon: Icons.chat_bubble,
                          label: AppLocalizations.of(context)!.questionCredit,
                          count: credits.aiQuestionCredits,
                          color: const Color(0xFF3A8D72),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(height: 32),
          // 24 saat cooldown bilgisi
          if (!_canWatch)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _remainingHours > 0
                          ? AppLocalizations.of(context)!.nextAdWaitHours(_remainingHours, _remainingMinutes)
                          : AppLocalizations.of(context)!.nextAdWaitMinutes(_remainingMinutes),
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          FilledButton.icon(
            onPressed: (_isLoading || !_canWatch) ? null : _watchAd,
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.play_circle),
            label: Text(_isLoading ? AppLocalizations.of(context)!.adLoading : AppLocalizations.of(context)!.watchAdButton),
            style: FilledButton.styleFrom(
              backgroundColor: _canWatch
                  ? const Color(0xFF3A8D72)
                  : Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(double.infinity, 56),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2530),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xFF3B6FB6),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.earnUnlimitedCredits,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditDisplay extends StatelessWidget {
  const _CreditDisplay({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 12),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
