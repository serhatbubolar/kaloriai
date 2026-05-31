import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/points_service.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/meal_log_controller.dart';
import 'add_meal_dialog.dart';
import 'widgets/meal_card.dart';

class DailyLogPage extends ConsumerStatefulWidget {
  const DailyLogPage({super.key});

  @override
  ConsumerState<DailyLogPage> createState() => _DailyLogPageState();
}

class _DailyLogPageState extends ConsumerState<DailyLogPage> {
  final _pointsService = PointsService();
  final _rewardedAdManager = RewardedAdManager();
  UserPoints? _userPoints;
  bool _isWatchingAd = false;

  @override
  void initState() {
    super.initState();
    _rewardedAdManager.loadRewardedAd();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mealLogProvider.notifier).loadMeals();
      _loadPoints();
      _recordLogin();
    });
  }

  @override
  void dispose() {
    _rewardedAdManager.dispose();
    super.dispose();
  }

  Future<void> _loadPoints() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final points = await _pointsService.getPoints(user.uid);
    if (mounted) {
      setState(() {
        _userPoints = points;
      });
    }
  }

  Future<void> _recordLogin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final bonusEarned = await _pointsService.recordDailyLogin(user.uid);
    if (bonusEarned && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('7 gün streak bonusu! +5 puan kazandın!'),
          backgroundColor: Color(0xFFC49A3C),
          duration: Duration(seconds: 3),
        ),
      );
      await _loadPoints();
    }
  }

  Future<void> _watchAdForPoints() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final canWatch = await _pointsService.canWatchAdForPoints(user.uid);
    if (!canWatch) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bugünkü reklam izleme limitine ulaştın (3/3)'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    setState(() {
      _isWatchingAd = true;
    });

    final shown = await _rewardedAdManager.show(
      onRewarded: () async {
        final earned = await _pointsService.onAdWatched(user.uid);
        if (earned && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('+1 puan kazandın!'),
              backgroundColor: Color(0xFF3A8D72),
            ),
          );
          await _loadPoints();
        }
      },
    );

    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reklam yüklenemedi, lütfen tekrar dene'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isWatchingAd = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final meals = ref.watch(mealLogProvider);
    final today = DateFormat('EEEE, d MMMM', 'tr_TR').format(DateTime.now());
    final totalCalories = meals.fold<int>(
      0,
      (sum, meal) => sum + meal.totalCalories,
    );

    final mealsForPoint = 3;
    final dailyMealsLogged = _userPoints?.dailyMealsLogged ?? 0;
    final mealPointClaimed = _userPoints?.dailyMealPointClaimed ?? false;
    final totalPoints = _userPoints?.totalPoints ?? 0;
    final dailyAdsWatched = _userPoints?.dailyAdsWatched ?? 0;
    final remainingAds = PointsService.maxDailyAds - dailyAdsWatched;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Banner reklam - sadece 1 tane, üstte
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: const AdBannerWidget(),
            ),
          ),

          // Tarih ve kalori özeti
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    today,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white60,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.todayMeals,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF3A8D72)
                                  .withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_fire_department,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$totalCalories kcal',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Büyük fotoğraf çek butonu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddMealDialog(),
                  ).then((_) {
                    // Dialog kapandığında puanları yenile
                    _loadPoints();
                  });
                },
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3A8D72).withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fotoğraf Çek',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Yemeğini kaydet ve puan kazan',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Günlük İlerleme Çubuğu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2530),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: mealPointClaimed
                        ? const Color(0xFF3A8D72).withValues(alpha: 0.5)
                        : const Color(0xFF3B6FB6).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              mealPointClaimed
                                  ? Icons.check_circle
                                  : Icons.restaurant_menu,
                              color: mealPointClaimed
                                  ? const Color(0xFF3A8D72)
                                  : const Color(0xFF3B6FB6),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Günlük Hedef',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC49A3C).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.stars,
                                color: Color(0xFFC49A3C),
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$totalPoints puan',
                                style: const TextStyle(
                                  color: Color(0xFFC49A3C),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // İlerleme çubuğu
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (dailyMealsLogged / mealsForPoint).clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          mealPointClaimed
                              ? const Color(0xFF3A8D72)
                              : const Color(0xFF3B6FB6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      mealPointClaimed
                          ? 'Bugün $dailyMealsLogged/$mealsForPoint yemek kaydettin - 1 puan kazandın!'
                          : 'Bugün $dailyMealsLogged/$mealsForPoint yemek kaydettin${dailyMealsLogged < mealsForPoint ? ' → ${mealsForPoint - dailyMealsLogged} yemek daha kaydet, 1 puan kazan' : ''}',
                      style: TextStyle(
                        color: mealPointClaimed
                            ? const Color(0xFF3A8D72)
                            : Colors.white70,
                        fontSize: 13,
                        fontWeight: mealPointClaimed
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    // Streak bilgisi
                    if (_userPoints != null && _userPoints!.currentStreak > 1) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            color: Color(0xFFC45B5B),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_userPoints!.currentStreak} gün üst üste giriş${_userPoints!.currentStreak % 7 == 0 ? '' : ' (${7 - (_userPoints!.currentStreak % 7)} gün sonra +5 bonus)'}',
                            style: const TextStyle(
                              color: Color(0xFFC45B5B),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Reklam İzle +1 Puan Butonu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: (_isWatchingAd || remainingAds <= 0)
                      ? null
                      : _watchAdForPoints,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: remainingAds > 0
                          ? const LinearGradient(
                              colors: [
                                Color(0xFFC49A3C),
                                Color(0xFFB8763A),
                              ],
                            )
                          : null,
                      color: remainingAds <= 0 ? const Color(0xFF1E2530) : null,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: remainingAds > 0
                          ? [
                              BoxShadow(
                                color: const Color(0xFFC49A3C)
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isWatchingAd)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        else
                          Icon(
                            Icons.play_circle_filled,
                            color: remainingAds > 0
                                ? Colors.white
                                : Colors.white38,
                            size: 24,
                          ),
                        const SizedBox(width: 10),
                        Text(
                          remainingAds > 0
                              ? 'Reklam İzle +1 Puan'
                              : 'Günlük limit doldu (${PointsService.maxDailyAds}/${PointsService.maxDailyAds})',
                          style: TextStyle(
                            color: remainingAds > 0
                                ? Colors.white
                                : Colors.white38,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (remainingAds > 0) ...[
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$remainingAds kalan',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Öğün listesi başlığı
          if (meals.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  'Bugünkü Öğünler',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          // Öğün listesi
          if (meals.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161B22),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF3B6FB6)
                                .withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.restaurant_menu_outlined,
                          size: 48,
                          color: Color(0xFF3B6FB6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!.noMealsToday,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)!.addFirstMeal,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final meal = meals[index];
                  return MealCard(entry: meal);
                }, childCount: meals.length),
              ),
            ),

          // Alt boşluk
          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),
        ],
      ),
    );
  }
}
