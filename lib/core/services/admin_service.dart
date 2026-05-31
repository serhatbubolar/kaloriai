import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/subscription/models/subscription_model.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Kullanıcının admin olup olmadığını kontrol et
  Future<bool> isAdmin(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      return data?['role'] == 'admin' || data?['isAdmin'] == true;
    } catch (e) {
      return false;
    }
  }

  /// Kullanıcıyı admin yap
  Future<void> setAdmin(String userId, bool isAdmin) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': isAdmin ? 'admin' : 'user',
        'isAdmin': isAdmin,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Admin durumu güncellenemedi: $e');
    }
  }

  /// Toplam kullanıcı sayısını getir
  Future<int> getTotalUsers() async {
    try {
      final snapshot = await _firestore.collection('users').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Aktif kullanıcı sayısını getir (son 30 gün içinde giriş yapan)
  Future<int> getActiveUsers() async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final snapshot = await _firestore
          .collection('users')
          .where('updatedAt', isGreaterThan: Timestamp.fromDate(thirtyDaysAgo))
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Abonelik istatistiklerini getir
  Future<Map<String, int>> getSubscriptionStats() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      final stats = <String, int>{
        'free': 0,
        'premium': 0,
        'premiumPlus': 0,
        'total': 0,
      };

      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['subscription'] != null) {
          final subscription = Subscription.fromMap(
            data['subscription'] as Map<String, dynamic>,
          );
          stats['total'] = (stats['total'] ?? 0) + 1;
          switch (subscription.type) {
            case SubscriptionType.free:
              stats['free'] = (stats['free'] ?? 0) + 1;
              break;
            case SubscriptionType.premium:
              stats['premium'] = (stats['premium'] ?? 0) + 1;
              break;
            case SubscriptionType.premiumPlus:
              stats['premiumPlus'] = (stats['premiumPlus'] ?? 0) + 1;
              break;
          }
        } else {
          stats['free'] = (stats['free'] ?? 0) + 1;
          stats['total'] = (stats['total'] ?? 0) + 1;
        }
      }

      return stats;
    } catch (e) {
      return {'free': 0, 'premium': 0, 'premiumPlus': 0, 'total': 0};
    }
  }

  /// Son 7 gün içinde kayıt olan kullanıcı sayısını getir
  Future<int> getNewUsersLast7Days() async {
    try {
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      final snapshot = await _firestore
          .collection('users')
          .where('createdAt', isGreaterThan: Timestamp.fromDate(sevenDaysAgo))
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Tüm kullanıcıları getir (sayfalama ile)
  Stream<QuerySnapshot> getUsers({int limit = 50}) {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Bildirim gönder (Firebase Cloud Messaging için)
  /// Not: Bu fonksiyon backend'de çalıştırılmalı, şimdilik sadece yapı hazır
  Future<void> sendNotification({
    required String title,
    required String body,
    String? userId,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Bildirim kaydını oluştur
      await _firestore.collection('notifications').add({
        'title': title,
        'body': body,
        'userId': userId, // null ise tüm kullanıcılara gönderilir
        'data': data ?? {},
        'createdAt': FieldValue.serverTimestamp(),
        'sent': false,
      });

      // Not: Gerçek bildirim gönderme işlemi Firebase Cloud Functions ile yapılmalı
      // Bu sadece bildirim kaydı oluşturur
    } catch (e) {
      throw Exception('Bildirim gönderilemedi: $e');
    }
  }

  /// Toplu mesaj gönder (Firestore messages koleksiyonuna)
  /// Cloud Function tarafından otomatik olarak işlenecek
  Future<void> sendBulkMessage({
    required String title,
    required String body,
    List<String>? userIds,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Admin mesaj kaydını oluştur (sent: false ile başla, Cloud Function işleyecek)
      await _firestore.collection('admin_messages').add({
        'title': title,
        'body': body,
        'type': 'bulk',
        'data': data ?? {},
        'sent': false, // Cloud Function bunu true yapacak
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Toplu mesaj gönderilemedi: $e');
    }
  }

  /// Zamanlanmış mesaj oluştur
  Future<void> scheduleMessage({
    required String title,
    required String body,
    required DateTime scheduledTime,
    List<String>? userIds,
    Map<String, dynamic>? data,
  }) async {
    try {
      // scheduledTime İstanbul saati olarak geliyor (local time, örn: 9:35)
      // İstanbul UTC+3, bu yüzden UTC'ye çevirmek için saat değerinden 3 çıkar
      // Örnek: 9:35 İstanbul = 6:35 UTC
      // Saat değerinden 3 çıkararak UTC zamanını oluştur
      final utcHour = scheduledTime.hour - 3;
      final utcDay = utcHour < 0 ? scheduledTime.day - 1 : scheduledTime.day;
      final utcScheduledTime = DateTime.utc(
        scheduledTime.year,
        scheduledTime.month,
        utcDay < 1 ? scheduledTime.day : utcDay,
        utcHour < 0 ? utcHour + 24 : utcHour,
        scheduledTime.minute,
      );

      await _firestore.collection('scheduled_messages').add({
        'title': title,
        'body': body,
        'scheduledTime': Timestamp.fromDate(utcScheduledTime),
        'data': data ?? {},
        'status': 'pending', // pending, sent, cancelled
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Zamanlanmış mesaj oluşturulamadı: $e');
    }
  }

  /// Zamanlanmış mesajları getir
  Stream<QuerySnapshot> getScheduledMessages({int limit = 100}) {
    return _firestore
        .collection('scheduled_messages')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Zamanlanmış mesajı sil
  Future<void> deleteScheduledMessage(String messageId) async {
    try {
      await _firestore.collection('scheduled_messages').doc(messageId).delete();
    } catch (e) {
      throw Exception('Zamanlanmış mesaj silinemedi: $e');
    }
  }

  /// Zamanlanmış mesajı iptal et
  Future<void> cancelScheduledMessage(String messageId) async {
    try {
      await _firestore.collection('scheduled_messages').doc(messageId).update({
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Zamanlanmış mesaj iptal edilemedi: $e');
    }
  }

  /// Bildirim geçmişini getir
  Stream<QuerySnapshot> getNotificationHistory({int limit = 50}) {
    return _firestore
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Kullanıcı detaylarını getir
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }
}
