import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/points_service.dart';

class RedeemPointsPage extends ConsumerStatefulWidget {
  const RedeemPointsPage({super.key});

  @override
  ConsumerState<RedeemPointsPage> createState() => _RedeemPointsPageState();
}

class _RedeemPointsPageState extends ConsumerState<RedeemPointsPage> {
  final _pointsService = PointsService();
  UserPoints? _userPoints;
  bool _isRedeeming = false;

  @override
  void initState() {
    super.initState();
    _loadPoints();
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

  Future<void> _redeemPoints(PointsRedemption redemption) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_userPoints == null || _userPoints!.totalPoints < redemption.points) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Yeterli puanın yok (${_userPoints?.totalPoints ?? 0}/${redemption.points})',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Onay diyaloğu
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Premium Satın Al'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${redemption.points} puan karşılığında ${redemption.days} gün premium kazanacaksın.',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2530),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Harcama:'),
                  Text(
                    '${redemption.points} puan',
                    style: const TextStyle(
                      color: Color(0xFFC49A3C),
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3A8D72),
            ),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isRedeeming = true;
    });

    try {
      final success = await _pointsService.redeemPoints(user.uid, redemption);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${redemption.days} gün premium aktif edildi!',
            ),
            backgroundColor: const Color(0xFF3A8D72),
          ),
        );
        await _loadPoints();
      } else if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yeterli puanınız yok'),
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
          _isRedeeming = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPoints = _userPoints?.totalPoints ?? 0;
    final remainingPremiumDays = _userPoints?.remainingPremiumDays ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Puanla Premium Al'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Mevcut puan
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFC49A3C), Color(0xFFB8763A)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC49A3C).withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.stars, size: 48, color: Colors.white),
                const SizedBox(height: 12),
                Text(
                  '$totalPoints',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Toplam Puan',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                if (remainingPremiumDays > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Mevcut premium: $remainingPremiumDays gün',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Premium Paketleri',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Puanlarınla premium erişim kazan',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 16),

          // Paket kartları
          ...PointsRedemption.values.map((redemption) {
            final canAfford = totalPoints >= redemption.points;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap:
                      (canAfford && !_isRedeeming)
                          ? () => _redeemPoints(redemption)
                          : null,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2530),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: canAfford
                            ? const Color(0xFF3A8D72).withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.1),
                        width: canAfford ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: canAfford
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF3B6FB6),
                                      Color(0xFF3A8D72),
                                    ],
                                  )
                                : null,
                            color: canAfford ? null : const Color(0xFF2A3040),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              '${redemption.days}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: canAfford
                                    ? Colors.white
                                    : Colors.white38,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                redemption.label,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: canAfford
                                      ? Colors.white
                                      : Colors.white38,
                                ),
                              ),
                              Text(
                                '${redemption.points} puan gerekli',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: canAfford
                                      ? Colors.white54
                                      : Colors.white24,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: canAfford
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF3A8D72),
                                      Color(0xFF3B6FB6),
                                    ],
                                  )
                                : null,
                            color: canAfford ? null : const Color(0xFF2A3040),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            canAfford ? 'Al' : '${redemption.points - totalPoints} eksik',
                            style: TextStyle(
                              color: canAfford
                                  ? Colors.white
                                  : Colors.white38,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 24),

          // Puan kazanma bilgisi
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2530),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF3B6FB6), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Puan Kazanma Yolları',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _pointInfoRow('Günlük 3 yemek kaydı', '+1 puan', 'Günlük 1x'),
                _pointInfoRow('Reklam izle', '+1 puan', 'Günlük 3x'),
                _pointInfoRow('7 gün üst üste giriş', '+5 puan', 'Haftalık 1x'),
                _pointInfoRow('Arkadaş davet et', '+10 puan', 'Sınırsız'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pointInfoRow(String action, String points, String limit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              action,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              points,
              style: const TextStyle(
                color: Color(0xFFC49A3C),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              limit,
              style: const TextStyle(color: Colors.white38, fontSize: 12),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
