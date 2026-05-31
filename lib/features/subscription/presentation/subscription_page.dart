import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/services/iap_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../l10n/app_localizations.dart';
import '../models/subscription_model.dart';

// Google Play Store Subscription Product ID'leri
// Bu ID'ler Google Play Console'da subscription olarak tanımlanmalıdır
const String premiumMonthlyProductId = 'premium_monthly'; // 199,99₺
const String premiumPlusMonthlyProductId = 'premium_plus_monthly'; // 399,99₺

final subscriptionProvider = FutureProvider.family<Subscription, String>((
  ref,
  userId,
) async {
  final service = SubscriptionService();
  return await service.getSubscription(userId);
});

final creditsProvider = FutureProvider.family<UserCredits, String>((
  ref,
  userId,
) async {
  final service = SubscriptionService();
  return await service.getCredits(userId);
});

class SubscriptionPage extends ConsumerStatefulWidget {
  const SubscriptionPage({super.key});

  @override
  ConsumerState<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends ConsumerState<SubscriptionPage> {
  final _iapService = IAPService.instance;
  bool _isPurchasing = false;
  StreamSubscription? _purchaseSubscription;

  @override
  void initState() {
    super.initState();
    // Her dakika abonelik durumunu kontrol et
    _startTimer();
    // Satın alma başarılı olduğunda aboneliği aktif et
    _iapService.onPurchaseSuccess = (productId) {
      _handlePurchaseSuccess(productId);
    };
    // Satın alma akışını dinle
    _purchaseSubscription = _iapService.purchaseUpdated.listen((purchases) {
      for (final purchase in purchases) {
        if (purchase.status == PurchaseStatus.purchased ||
            purchase.status == PurchaseStatus.restored) {
          _handlePurchaseSuccess(purchase.productID);
        } else if (purchase.status == PurchaseStatus.error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.purchaseError(purchase.error?.toString() ?? '')),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
          setState(() {
            _isPurchasing = false;
          });
        }
      }
    });
  }

  Future<void> _handlePurchaseSuccess(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    SubscriptionType subscriptionType;
    if (productId == premiumMonthlyProductId ||
        productId == 'android.test.purchased') {
      subscriptionType = SubscriptionType.premium;
    } else if (productId == premiumPlusMonthlyProductId) {
      subscriptionType = SubscriptionType.premiumPlus;
    } else {
      return;
    }

    try {
      final subscriptionService = SubscriptionService();
      final endDate = DateTime.now().add(const Duration(days: 30));
      await subscriptionService.updateSubscription(
        user.uid,
        subscriptionType,
        endDate: endDate,
      );

      // Provider'ları yenile
      ref.invalidate(subscriptionProvider(user.uid));
      ref.invalidate(creditsProvider(user.uid));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.subscriptionActivated(
                subscriptionType == SubscriptionType.premium 
                  ? AppLocalizations.of(context)!.premium 
                  : AppLocalizations.of(context)!.premiumPlus,
              ),
            ),
            backgroundColor: const Color(0xFF3A8D72),
          ),
        );
      }

      setState(() {
        _isPurchasing = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.subscriptionActivationFailed(e.toString())),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      setState(() {
        _isPurchasing = false;
      });
    }
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }

  void _startTimer() {
    Future.delayed(const Duration(minutes: 1), () {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          ref.invalidate(subscriptionProvider(user.uid));
        }
        _startTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.needLogin)),
      );
    }

    final subscriptionAsync = ref.watch(subscriptionProvider(user.uid));
    final creditsAsync = ref.watch(creditsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.subscriptionTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          subscriptionAsync.when(
            data: (subscription) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CurrentPlanCard(subscription: subscription),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.subscriptionPackages,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  _SubscriptionCard(
                    title: AppLocalizations.of(context)!.freePlan,
                    price: AppLocalizations.of(context)!.freePlanPrice,
                    period: AppLocalizations.of(context)!.freePlanPeriod,
                    features: [
                      AppLocalizations.of(context)!.freePlanFeatures1,
                      AppLocalizations.of(context)!.freePlanFeatures2,
                      AppLocalizations.of(context)!.freePlanFeatures3,
                    ],
                    isSelected: subscription.type == SubscriptionType.free,
                    onTap: () {
                      // Zaten ücretsiz
                    },
                    gradient: const [Color(0xFF1E2530), Color(0xFF1E2530)],
                  ),
                  const SizedBox(height: 12),
                  _SubscriptionCard(
                    title: AppLocalizations.of(context)!.premium,
                    price: AppLocalizations.of(context)!.premiumPlanPrice,
                    period: AppLocalizations.of(context)!.premiumPlanPeriod,
                    features: [
                      AppLocalizations.of(context)!.premiumPlanFeatures1,
                      AppLocalizations.of(context)!.premiumPlanFeatures2,
                      AppLocalizations.of(context)!.premiumPlanFeatures3,
                      AppLocalizations.of(context)!.premiumPlanFeatures4,
                    ],
                    isSelected: subscription.type == SubscriptionType.premium,
                    onTap: () {
                      _showPurchaseDialog(
                        context,
                        ref,
                        user.uid,
                        SubscriptionType.premium,
                      );
                    },
                    gradient: const [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                  ),
                  const SizedBox(height: 12),
                  _SubscriptionCard(
                    title: AppLocalizations.of(context)!.premiumPlus,
                    price: AppLocalizations.of(context)!.premiumPlusPlanPrice,
                    period: AppLocalizations.of(context)!.premiumPlanPeriod,
                    features: [
                      AppLocalizations.of(context)!.premiumPlusPlanFeatures1,
                      AppLocalizations.of(context)!.premiumPlusPlanFeatures2,
                      AppLocalizations.of(context)!.premiumPlusPlanFeatures3,
                      AppLocalizations.of(context)!.premiumPlusPlanFeatures4,
                      AppLocalizations.of(context)!.premiumPlusPlanFeatures5,
                      AppLocalizations.of(context)!.premiumPlusPlanFeatures6,
                    ],
                    isSelected:
                        subscription.type == SubscriptionType.premiumPlus,
                    onTap: () {
                      _showPurchaseDialog(
                        context,
                        ref,
                        user.uid,
                        SubscriptionType.premiumPlus,
                      );
                    },
                    gradient: const [Color(0xFFC45B5B), Color(0xFFB8763A)],
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text(AppLocalizations.of(context)!.errorOccurred(error.toString()))),
          ),
          const SizedBox(height: 24),
          creditsAsync.when(
            data: (credits) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2530),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mevcut Haklarınız',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _CreditItem(
                          icon: Icons.restaurant_menu,
                          label: 'Öğün',
                          count: credits.mealCredits,
                          color: const Color(0xFF3B6FB6),
                        ),
                        _CreditItem(
                          icon: Icons.chat_bubble,
                          label: 'Soru',
                          count: credits.aiQuestionCredits,
                          color: const Color(0xFF3A8D72),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(height: 24),
          // Restore Purchases butonu
          OutlinedButton.icon(
            onPressed: _isPurchasing
                ? null
                : () async {
                    setState(() {
                      _isPurchasing = true;
                    });

                    try {
                      await _iapService.restorePurchases();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Satın almalar geri yüklendi'),
                            backgroundColor: Color(0xFF3A8D72),
                          ),
                        );
                        // Provider'ları yenile
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          ref.invalidate(subscriptionProvider(user.uid));
                          ref.invalidate(creditsProvider(user.uid));
                        }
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
                      if (mounted) {
                        setState(() {
                          _isPurchasing = false;
                        });
                      }
                    }
                  },
            icon: const Icon(Icons.restore),
            label: const Text('Satın Almaları Geri Yükle'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(double.infinity, 56),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPurchaseDialog(
    BuildContext context,
    WidgetRef ref,
    String userId,
    SubscriptionType type,
  ) async {
    try {
      // IAP servisinin kullanılabilir olup olmadığını kontrol et
      if (!_iapService.isAvailable) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Satın alma servisi şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyin.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      // Ürünleri yükle
      await _iapService.loadProducts();

      // Ürün fiyatını bul
      String productId;
      switch (type) {
        case SubscriptionType.premium:
          productId = premiumMonthlyProductId;
          break;
        case SubscriptionType.premiumPlus:
          productId = premiumPlusMonthlyProductId;
          break;
        default:
          return;
      }

      // Ürünlerin yüklendiğini kontrol et
      if (_iapService.products.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ürünler yüklenemedi. Lütfen internet bağlantınızı kontrol edip tekrar deneyin.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      // Ürünü bul
      ProductDetails product;
      try {
        product = _iapService.products.firstWhere((p) => p.id == productId);
      } catch (e) {
        // Ürün bulunamadıysa ilk ürünü kullan (test için)
        if (_iapService.products.isNotEmpty) {
          product = _iapService.products.first;
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ürün bulunamadı: $productId'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      final productDetails = product; // Non-null olarak kullanmak için

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Abonelik Satın Al'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${type == SubscriptionType.premium ? "Premium" : "Premium Plus"} paketini satın almak istiyor musunuz?',
              ),
              const SizedBox(height: 12),
              if (productDetails.price.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2530),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Fiyat:'),
                      Text(
                        productDetails.price,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3A8D72),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2530),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Fiyat:'),
                      Text(
                        'Yükleniyor...',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3A8D72),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: _isPurchasing
                  ? null
                  : () async {
                      setState(() {
                        _isPurchasing = true;
                      });

                      try {
                        // Satın alma işlemini başlat
                        final success = await _iapService.buySubscription(type);

                        if (!mounted) return;

                        Navigator.pop(context);

                        if (success) {
                          // Satın alma akışı IAP servisinde işlenecek
                          // Başarılı olduğunda abonelik aktif edilecek
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ödeme işlemi başlatıldı...'),
                              backgroundColor: Color(0xFF3A8D72),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Satın alma başlatılamadı. Lütfen tekrar deneyin.',
                              ),
                              backgroundColor: Colors.redAccent,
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
                        if (mounted) {
                          setState(() {
                            _isPurchasing = false;
                          });
                        }
                      }
                    },
              child: _isPurchasing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Satın Al'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dialog açılırken hata oluştu: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}

class _CurrentPlanCard extends StatelessWidget {
  const _CurrentPlanCard({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    String planName;
    Color planColor;
    if (subscription.type == SubscriptionType.free) {
      planName = 'Ücretsiz Plan';
      planColor = Colors.grey;
    } else if (subscription.type == SubscriptionType.premium) {
      planName = 'Premium';
      planColor = const Color(0xFF3B6FB6);
    } else {
      planName = 'Premium Plus';
      planColor = const Color(0xFFC45B5B);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            planColor.withValues(alpha: 0.2),
            planColor.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: planColor.withValues(alpha: 0.3), width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.star, color: planColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  planName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subscription.endDate != null) ...[
                  Text(
                    'Bitiş: ${_formatDate(subscription.endDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Builder(
                    builder: (context) {
                      final now = DateTime.now();
                      final endDate = subscription.endDate!;
                      if (endDate.isAfter(now)) {
                        final difference = endDate.difference(now);
                        final days = difference.inDays;
                        final hours = difference.inHours % 24;
                        return Text(
                          days > 0
                              ? 'Kalan: $days gün ${hours > 0 ? '$hours saat' : ''}'
                              : 'Kalan: $hours saat',
                          style: TextStyle(
                            fontSize: 11,
                            color: planColor,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({
    required this.title,
    required this.price,
    required this.period,
    required this.features,
    required this.isSelected,
    required this.onTap,
    required this.gradient,
  });

  final String title;
  final String price;
  final String period;
  final List<String> features;
  final bool isSelected;
  final VoidCallback onTap;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: gradient.map((c) => c.withValues(alpha: 0.15)).toList(),
            ),
            border: Border.all(
              color: isSelected
                  ? gradient[0]
                  : Colors.white.withValues(alpha: 0.1),
              width: isSelected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: gradient[0],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Aktif',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: gradient[0],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '/ $period',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...features.map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 18, color: gradient[0]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          feature,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreditItem extends StatelessWidget {
  const _CreditItem({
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
