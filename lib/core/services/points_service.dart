import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Puan sistemi modeli
class UserPoints {
  UserPoints({
    this.totalPoints = 0,
    this.dailyMealsLogged = 0,
    this.dailyAdsWatched = 0,
    this.dailyMealPointClaimed = false,
    DateTime? lastDailyReset,
    this.currentStreak = 0,
    this.lastLoginDate,
    this.totalFriendsInvited = 0,
    this.premiumEndDate,
  }) : lastDailyReset = lastDailyReset ?? DateTime.now();

  final int totalPoints;
  final int dailyMealsLogged;
  final int dailyAdsWatched;
  final bool dailyMealPointClaimed;
  final DateTime lastDailyReset;
  final int currentStreak;
  final String? lastLoginDate;
  final int totalFriendsInvited;
  final DateTime? premiumEndDate;

  /// Premium puanla mı kazanılmış
  bool get hasPremiumFromPoints {
    if (premiumEndDate == null) return false;
    return DateTime.now().isBefore(premiumEndDate!);
  }

  /// Kalan premium gün sayısı
  int get remainingPremiumDays {
    if (premiumEndDate == null) return 0;
    final diff = premiumEndDate!.difference(DateTime.now()).inDays;
    return diff > 0 ? diff : 0;
  }

  /// 150 puana kaç gün kaldığını hesapla (günlük ortalama 4 puan varsayımı)
  int get daysToTarget {
    if (totalPoints >= 150) return 0;
    final remaining = 150 - totalPoints;
    return (remaining / 4).ceil();
  }

  Map<String, dynamic> toMap() {
    return {
      'totalPoints': totalPoints,
      'dailyMealsLogged': dailyMealsLogged,
      'dailyAdsWatched': dailyAdsWatched,
      'dailyMealPointClaimed': dailyMealPointClaimed,
      'lastDailyReset': Timestamp.fromDate(lastDailyReset),
      'currentStreak': currentStreak,
      'lastLoginDate': lastLoginDate,
      'totalFriendsInvited': totalFriendsInvited,
      'premiumEndDate': premiumEndDate != null
          ? Timestamp.fromDate(premiumEndDate!)
          : null,
    };
  }

  factory UserPoints.fromMap(Map<String, dynamic> map) {
    return UserPoints(
      totalPoints: (map['totalPoints'] as num?)?.toInt() ?? 0,
      dailyMealsLogged: (map['dailyMealsLogged'] as num?)?.toInt() ?? 0,
      dailyAdsWatched: (map['dailyAdsWatched'] as num?)?.toInt() ?? 0,
      dailyMealPointClaimed: map['dailyMealPointClaimed'] as bool? ?? false,
      lastDailyReset:
          (map['lastDailyReset'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      lastLoginDate: map['lastLoginDate'] as String?,
      totalFriendsInvited:
          (map['totalFriendsInvited'] as num?)?.toInt() ?? 0,
      premiumEndDate: (map['premiumEndDate'] as Timestamp?)?.toDate(),
    );
  }

  UserPoints copyWith({
    int? totalPoints,
    int? dailyMealsLogged,
    int? dailyAdsWatched,
    bool? dailyMealPointClaimed,
    DateTime? lastDailyReset,
    int? currentStreak,
    String? lastLoginDate,
    int? totalFriendsInvited,
    DateTime? premiumEndDate,
  }) {
    return UserPoints(
      totalPoints: totalPoints ?? this.totalPoints,
      dailyMealsLogged: dailyMealsLogged ?? this.dailyMealsLogged,
      dailyAdsWatched: dailyAdsWatched ?? this.dailyAdsWatched,
      dailyMealPointClaimed:
          dailyMealPointClaimed ?? this.dailyMealPointClaimed,
      lastDailyReset: lastDailyReset ?? this.lastDailyReset,
      currentStreak: currentStreak ?? this.currentStreak,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      totalFriendsInvited:
          totalFriendsInvited ?? this.totalFriendsInvited,
      premiumEndDate: premiumEndDate ?? this.premiumEndDate,
    );
  }
}

/// Puan harcama seçenekleri
enum PointsRedemption {
  oneDay(points: 10, days: 1, label: '1 Gün Premium'),
  threeDays(points: 25, days: 3, label: '3 Gün Premium'),
  sevenDays(points: 50, days: 7, label: '7 Gün Premium'),
  thirtyDays(points: 150, days: 30, label: '30 Gün Premium');

  const PointsRedemption({
    required this.points,
    required this.days,
    required this.label,
  });

  final int points;
  final int days;
  final String label;
}

/// Puan sistemi servisi
class PointsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Günlük limitleri
  static const int maxDailyAds = 3;
  static const int mealsForPoint = 3;
  static const int streakDaysForBonus = 7;
  static const int streakBonusPoints = 5;
  static const int invitePoints = 10;

  /// Kullanıcının puanlarını getir
  Future<UserPoints> getPoints(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (data?['points'] != null) {
        var points =
            UserPoints.fromMap(data!['points'] as Map<String, dynamic>);
        // Günlük sıfırlama kontrolü
        points = await _checkDailyReset(userId, points);
        return points;
      }
      // İlk kez: boş puan oluştur
      final newPoints = UserPoints();
      await _updatePoints(userId, newPoints);
      return newPoints;
    } catch (e) {
      if (kDebugMode) debugPrint('Puan getirme hatası: $e');
      return UserPoints();
    }
  }

  /// Günlük sıfırlama kontrolü
  Future<UserPoints> _checkDailyReset(
      String userId, UserPoints points) async {
    final now = DateTime.now();
    final lastReset = points.lastDailyReset;
    final isSameDay = now.year == lastReset.year &&
        now.month == lastReset.month &&
        now.day == lastReset.day;

    if (!isSameDay) {
      // Yeni gün: günlük sayaçları sıfırla
      final updatedPoints = points.copyWith(
        dailyMealsLogged: 0,
        dailyAdsWatched: 0,
        dailyMealPointClaimed: false,
        lastDailyReset: now,
      );
      await _updatePoints(userId, updatedPoints);
      return updatedPoints;
    }
    return points;
  }

  /// Puanları güncelle
  Future<void> _updatePoints(String userId, UserPoints points) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'points': points.toMap(),
      }, SetOptions(merge: true));
    } catch (e) {
      if (kDebugMode) debugPrint('Puan güncelleme hatası: $e');
    }
  }

  /// Yemek kaydedildiğinde çağır
  /// Döndürür: { 'mealsLogged': int, 'pointEarned': bool }
  Future<Map<String, dynamic>> onMealLogged(String userId) async {
    var points = await getPoints(userId);

    final newMealsLogged = points.dailyMealsLogged + 1;
    bool pointEarned = false;

    // 3 yemek kaydedildiğinde +1 puan (günde 1 kez)
    if (newMealsLogged >= mealsForPoint && !points.dailyMealPointClaimed) {
      points = points.copyWith(
        totalPoints: points.totalPoints + 1,
        dailyMealsLogged: newMealsLogged,
        dailyMealPointClaimed: true,
      );
      pointEarned = true;
    } else {
      points = points.copyWith(dailyMealsLogged: newMealsLogged);
    }

    await _updatePoints(userId, points);
    return {
      'mealsLogged': newMealsLogged,
      'pointEarned': pointEarned,
      'totalPoints': points.totalPoints,
    };
  }

  /// Reklam izlendiğinde +1 puan
  /// Döndürür: true ise puan kazanıldı, false ise limit doldu
  Future<bool> onAdWatched(String userId) async {
    var points = await getPoints(userId);

    if (points.dailyAdsWatched >= maxDailyAds) {
      return false; // Günlük limit doldu
    }

    points = points.copyWith(
      totalPoints: points.totalPoints + 1,
      dailyAdsWatched: points.dailyAdsWatched + 1,
    );

    await _updatePoints(userId, points);
    return true;
  }

  /// Günlük giriş kaydı (streak sistemi)
  /// Döndürür: streakBonusEarned
  Future<bool> recordDailyLogin(String userId) async {
    var points = await getPoints(userId);
    final today = _dateString(DateTime.now());
    final yesterday = _dateString(
        DateTime.now().subtract(const Duration(days: 1)));

    if (points.lastLoginDate == today) {
      return false; // Bugün zaten giriş yapılmış
    }

    int newStreak;
    bool bonusEarned = false;

    if (points.lastLoginDate == yesterday) {
      // Ardışık giriş
      newStreak = points.currentStreak + 1;
    } else {
      // Seri kırıldı
      newStreak = 1;
    }

    // 7 günlük streak bonusu
    if (newStreak >= streakDaysForBonus && newStreak % streakDaysForBonus == 0) {
      points = points.copyWith(
        totalPoints: points.totalPoints + streakBonusPoints,
        currentStreak: newStreak,
        lastLoginDate: today,
      );
      bonusEarned = true;
    } else {
      points = points.copyWith(
        currentStreak: newStreak,
        lastLoginDate: today,
      );
    }

    await _updatePoints(userId, points);
    return bonusEarned;
  }

  /// Arkadaş davet puanı
  Future<void> onFriendInvited(String userId) async {
    var points = await getPoints(userId);
    points = points.copyWith(
      totalPoints: points.totalPoints + invitePoints,
      totalFriendsInvited: points.totalFriendsInvited + 1,
    );
    await _updatePoints(userId, points);
  }

  /// Puanları premium'a dönüştür
  /// Döndürür: başarılı mı?
  Future<bool> redeemPoints(
      String userId, PointsRedemption redemption) async {
    var points = await getPoints(userId);

    if (points.totalPoints < redemption.points) {
      return false; // Yeterli puan yok
    }

    // Mevcut premium süresine ekle veya bugünden başlat
    DateTime startDate;
    if (points.premiumEndDate != null &&
        points.premiumEndDate!.isAfter(DateTime.now())) {
      startDate = points.premiumEndDate!;
    } else {
      startDate = DateTime.now();
    }

    final newEndDate = startDate.add(Duration(days: redemption.days));

    points = points.copyWith(
      totalPoints: points.totalPoints - redemption.points,
      premiumEndDate: newEndDate,
    );

    await _updatePoints(userId, points);
    return true;
  }

  /// Bugünkü reklam izleme hakkı kaldı mı
  Future<bool> canWatchAdForPoints(String userId) async {
    final points = await getPoints(userId);
    return points.dailyAdsWatched < maxDailyAds;
  }

  /// Kalan reklam izleme hakkı
  Future<int> remainingAdWatches(String userId) async {
    final points = await getPoints(userId);
    return maxDailyAds - points.dailyAdsWatched;
  }

  String _dateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
