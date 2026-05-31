import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/subscription/models/subscription_model.dart';

class SubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Kullanıcının aboneliğini getir
  Future<Subscription> getSubscription(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (data?['subscription'] != null) {
        final subscription = Subscription.fromMap(
          data!['subscription'] as Map<String, dynamic>,
        );
        // Süresi dolmuşsa free'e düşür ve hakları sıfırla
        if (subscription.isExpired && subscription.isPremium) {
          await updateSubscription(userId, SubscriptionType.free);
          // Hakları 5 öğün + 5 soru olarak sıfırla
          await updateCredits(
            userId,
            UserCredits(mealCredits: 5, aiQuestionCredits: 5),
          );
          return Subscription(
            type: SubscriptionType.free,
            startDate: DateTime.now(),
          );
        }
        return subscription;
      }
      return Subscription(
        type: SubscriptionType.free,
        startDate: DateTime.now(),
      );
    } catch (e) {
      return Subscription(
        type: SubscriptionType.free,
        startDate: DateTime.now(),
      );
    }
  }

  /// Abonelik güncelle
  Future<void> updateSubscription(
    String userId,
    SubscriptionType type, {
    DateTime? endDate,
  }) async {
    try {
      final subscription = Subscription(
        type: type,
        startDate: DateTime.now(),
        endDate: endDate,
      );
      await _firestore.collection('users').doc(userId).update({
        'subscription': subscription.toMap(),
      });

      // Premium'a geçişte 100 hak ver
      if (type == SubscriptionType.premium) {
        final credits = await getCredits(userId);
        // Eğer haklar 100'den azsa 100'e çıkar
        if (credits.mealCredits < 100 || credits.aiQuestionCredits < 100) {
          await updateCredits(
            userId,
            credits.copyWith(
              mealCredits: credits.mealCredits < 100
                  ? 100
                  : credits.mealCredits,
              aiQuestionCredits: credits.aiQuestionCredits < 100
                  ? 100
                  : credits.aiQuestionCredits,
            ),
          );
        }
      }
    } catch (e) {
      throw Exception('Abonelik güncellenemedi: $e');
    }
  }

  /// Kullanıcı haklarını getir
  Future<UserCredits> getCredits(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (data?['credits'] != null) {
        return UserCredits.fromMap(data!['credits'] as Map<String, dynamic>);
      }
      return UserCredits();
    } catch (e) {
      return UserCredits();
    }
  }

  /// Hakları güncelle
  Future<void> updateCredits(String userId, UserCredits credits) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'credits': credits.toMap(),
      });
    } catch (e) {
      throw Exception('Haklar güncellenemedi: $e');
    }
  }

  /// Öğün ekleme hakkı kullan
  Future<bool> useMealCredit(String userId) async {
    final subscription = await getSubscription(userId);

    // Premium Plus'ta sınırsız
    if (subscription.isPremiumPlus) {
      return true;
    }

    // Premium'da 100 hak kontrolü
    if (subscription.type == SubscriptionType.premium) {
      final credits = await getCredits(userId);
      if (credits.mealCredits > 0) {
        await updateCredits(
          userId,
          credits.copyWith(mealCredits: credits.mealCredits - 1),
        );
        return true;
      }
      return false;
    }

    // Free'de 5 hak kontrolü
    final credits = await getCredits(userId);
    if (credits.mealCredits > 0) {
      await updateCredits(
        userId,
        credits.copyWith(mealCredits: credits.mealCredits - 1),
      );
      return true;
    }
    return false;
  }

  /// AI soru hakkı kullan
  Future<bool> useAiQuestionCredit(String userId) async {
    final subscription = await getSubscription(userId);

    // Premium Plus'ta sınırsız
    if (subscription.isPremiumPlus) {
      return true;
    }

    // Premium'da 100 hak kontrolü
    if (subscription.type == SubscriptionType.premium) {
      final credits = await getCredits(userId);
      if (credits.aiQuestionCredits > 0) {
        await updateCredits(
          userId,
          credits.copyWith(aiQuestionCredits: credits.aiQuestionCredits - 1),
        );
        return true;
      }
      return false;
    }

    // Free'de 5 hak kontrolü
    final credits = await getCredits(userId);
    if (credits.aiQuestionCredits > 0) {
      await updateCredits(
        userId,
        credits.copyWith(aiQuestionCredits: credits.aiQuestionCredits - 1),
      );
      return true;
    }
    return false;
  }

  /// Son reklam izleme zamanını getir
  Future<DateTime?> getLastAdWatchTime(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (data?['lastAdWatchTime'] != null) {
        return (data!['lastAdWatchTime'] as Timestamp).toDate();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Son reklam izleme zamanını kaydet
  Future<void> setLastAdWatchTime(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'lastAdWatchTime': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Son reklam zamanı kaydedilemedi: $e');
    }
  }

  /// Reklam izleme için 24 saat geçti mi kontrol et
  Future<bool> canWatchAd(String userId) async {
    final lastWatchTime = await getLastAdWatchTime(userId);
    if (lastWatchTime == null) {
      return true; // Hiç reklam izlenmemiş
    }

    final now = DateTime.now();
    final difference = now.difference(lastWatchTime);
    return difference.inHours >= 24;
  }

  /// Kalan süreyi saat cinsinden getir
  Future<int> getRemainingHours(String userId) async {
    final lastWatchTime = await getLastAdWatchTime(userId);
    if (lastWatchTime == null) {
      return 0;
    }

    final now = DateTime.now();
    final difference = now.difference(lastWatchTime);
    final remaining = 24 - difference.inHours;
    return remaining > 0 ? remaining : 0;
  }

  /// Kalan süreyi dakika cinsinden getir
  Future<int> getRemainingMinutes(String userId) async {
    final lastWatchTime = await getLastAdWatchTime(userId);
    if (lastWatchTime == null) {
      return 0;
    }

    final now = DateTime.now();
    final difference = now.difference(lastWatchTime);
    final totalMinutes = 24 * 60;
    final elapsedMinutes = difference.inMinutes;
    final remaining = totalMinutes - elapsedMinutes;
    return remaining > 0 ? remaining % 60 : 0;
  }

  /// Reklam izleme ile hak kazan
  Future<void> earnCreditsFromAd(String userId) async {
    // 24 saat kontrolü
    final canWatch = await canWatchAd(userId);
    if (!canWatch) {
      throw Exception('24 saat geçmeden tekrar reklam izleyemezsiniz');
    }

    // Son izleme zamanını kaydet
    await setLastAdWatchTime(userId);

    // Hakları ekle
    final credits = await getCredits(userId);
    await updateCredits(
      userId,
      credits.copyWith(
        mealCredits: credits.mealCredits + 2,
        aiQuestionCredits: credits.aiQuestionCredits + 2,
      ),
    );
  }
}
