import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/services/points_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_panel_page.dart';
import '../../messages/presentation/messages_page.dart';
import '../../subscription/presentation/redeem_points_page.dart';
import '../../subscription/presentation/subscription_page.dart';
import '../controllers/profile_controller.dart';
import 'settings/activity_level_settings_page.dart';
import 'settings/app_settings_page.dart';
import 'settings/calorie_goal_settings_page.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final AdminService _adminService = AdminService();
  final PointsService _pointsService = PointsService();
  final _rewardedAdManager = RewardedAdManager();
  bool _isAdmin = false;
  UserPoints? _userPoints;
  bool _isWatchingAd = false;

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
    _loadPoints();
    _rewardedAdManager.loadRewardedAd();
  }

  @override
  void dispose() {
    _rewardedAdManager.dispose();
    super.dispose();
  }

  Future<void> _checkAdminStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final isAdmin = await _adminService.isAdmin(user.uid);
      setState(() {
        _isAdmin = isAdmin;
      });
    }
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
    final user = FirebaseAuth.instance.currentUser;
    final settings = ref.watch(profileSettingsProvider);

    final totalPoints = _userPoints?.totalPoints ?? 0;
    final remainingPremiumDays = _userPoints?.remainingPremiumDays ?? 0;
    final hasPremiumFromPoints = _userPoints?.hasPremiumFromPoints ?? false;
    final currentStreak = _userPoints?.currentStreak ?? 0;
    final dailyAdsWatched = _userPoints?.dailyAdsWatched ?? 0;
    final remainingAds = PointsService.maxDailyAds - dailyAdsWatched;
    final daysToTarget = _userPoints?.daysToTarget ?? 0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Kullanıcı bilgisi
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3A8D72).withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    (user?.displayName ?? user?.email ?? 'K')
                        .substring(0, 1)
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? 'İsimsiz Sporcu',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Puan Kartı
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2530),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFC49A3C).withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.stars, color: Color(0xFFC49A3C), size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Toplam Puan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$totalPoints / 150',
                    style: const TextStyle(
                      color: Color(0xFFC49A3C),
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // İlerleme çubuğu 150 puan hedefi
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (totalPoints / 150).clamp(0.0, 1.0),
                  minHeight: 12,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFC49A3C),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (totalPoints < 150)
                Text(
                  '150 puana daha $daysToTarget gün',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                )
              else
                const Text(
                  '30 gün premium kazanabilirsin!',
                  style: TextStyle(
                    color: Color(0xFF3A8D72),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (currentStreak > 0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Color(0xFFC45B5B),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$currentStreak gün streak',
                      style: const TextStyle(
                        color: Color(0xFFC45B5B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              // Puanla premium al butonu
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const RedeemPointsPage(),
                      ),
                    ).then((_) => _loadPoints());
                  },
                  icon: const Icon(Icons.redeem, size: 18),
                  label: Text(
                    totalPoints >= 10
                        ? 'Puanlarını Premiuma Dönüştür'
                        : '150 puanla 30 gün premium kazanın!',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC49A3C),
                    side: const BorderSide(color: Color(0xFFC49A3C)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Premium Durumu
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2530),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasPremiumFromPoints
                  ? const Color(0xFF3A8D72).withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: hasPremiumFromPoints
                      ? const Color(0xFF3A8D72).withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  hasPremiumFromPoints ? Icons.verified : Icons.lock_clock,
                  color: hasPremiumFromPoints
                      ? const Color(0xFF3A8D72)
                      : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Premium Süreniz',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      hasPremiumFromPoints
                          ? '$remainingPremiumDays gün kaldı'
                          : '0 gün',
                      style: TextStyle(
                        color: hasPremiumFromPoints
                            ? const Color(0xFF3A8D72)
                            : Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Büyük Reklam İzle Butonu
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap:
                (_isWatchingAd || remainingAds <= 0) ? null : _watchAdForPoints,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              decoration: BoxDecoration(
                gradient: remainingAds > 0
                    ? const LinearGradient(
                        colors: [Color(0xFFC49A3C), Color(0xFFB8763A)],
                      )
                    : null,
                color: remainingAds <= 0 ? const Color(0xFF1E2530) : null,
                borderRadius: BorderRadius.circular(20),
                boxShadow: remainingAds > 0
                    ? [
                        BoxShadow(
                          color:
                              const Color(0xFFC49A3C).withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isWatchingAd)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  else
                    Icon(
                      Icons.play_circle_filled,
                      color:
                          remainingAds > 0 ? Colors.white : Colors.white38,
                      size: 32,
                    ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        remainingAds > 0
                            ? 'Reklam İzle +1 Puan'
                            : 'Günlük limit doldu',
                        style: TextStyle(
                          color: remainingAds > 0
                              ? Colors.white
                              : Colors.white38,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        remainingAds > 0
                            ? 'Bugün $remainingAds reklam hakkın kaldı'
                            : 'Yarın tekrar dene',
                        style: TextStyle(
                          color: remainingAds > 0
                              ? Colors.white70
                              : Colors.white24,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Ayarlar bölümü
        _ProfileTile(
          icon: Icons.flag_rounded,
          title: AppLocalizations.of(context)!.dailyCalorieGoal,
          value: '${settings.dailyCalorieGoal} kcal',
          color: const Color(0xFF3B6FB6),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CalorieGoalSettingsPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ProfileTile(
          icon: Icons.run_circle_outlined,
          title: AppLocalizations.of(context)!.activityLevel,
          value: settings.activityLevel.label,
          color: const Color(0xFF3A8D72),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ActivityLevelSettingsPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ProfileTile(
          icon: Icons.settings_outlined,
          title: AppLocalizations.of(context)!.appSettings,
          value: settings.notificationsEnabled
              ? AppLocalizations.of(context)!.notificationsOn
              : AppLocalizations.of(context)!.notificationsOff,
          color: const Color(0xFFC45B5B),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const AppSettingsPage()),
            );
          },
        ),
        const SizedBox(height: 12),
        _ProfileTile(
          icon: Icons.star,
          title: AppLocalizations.of(context)!.subscriptionTitle,
          value: AppLocalizations.of(context)!.viewPackages,
          color: const Color(0xFFC49A3C),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const SubscriptionPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user?.uid)
              .collection('messages')
              .where('read', isEqualTo: false)
              .snapshots(),
          builder: (context, snapshot) {
            final unreadCount = snapshot.data?.docs.length ?? 0;
            return _ProfileTile(
              icon: Icons.message_outlined,
              title: AppLocalizations.of(context)!.myMessages,
              value: unreadCount > 0
                  ? AppLocalizations.of(context)!.unreadMessage(unreadCount)
                  : AppLocalizations.of(context)!.adminMessages,
              color: const Color(0xFF3B6FB6),
              badge: unreadCount > 0 ? unreadCount : null,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const MessagesPage(),
                  ),
                );
              },
            );
          },
        ),
        if (_isAdmin) ...[
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.admin_panel_settings,
            title: AppLocalizations.of(context)!.adminPanelTitle,
            value: AppLocalizations.of(context)!.managementAndStatistics,
            color: const Color(0xFFC45B5B),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AdminPanelPage(),
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: () => FirebaseAuth.instance.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Çıkış yap'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
            foregroundColor: Colors.redAccent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback? onTap;
  final int? badge;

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
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.1),
                color.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                if (badge != null && badge! > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        badge! > 99 ? '99+' : badge.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              value,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}
