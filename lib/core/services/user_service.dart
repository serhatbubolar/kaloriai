import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/profile/models/user_settings.dart';
import '../../features/subscription/models/subscription_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Kullanıcı kaydı oluştur veya güncelle
  Future<void> createOrUpdateUser({
    required String userId,
    required String email,
    String? displayName,
  }) async {
    try {
      final userData = {
        'email': email,
        'displayName': displayName ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('users')
          .doc(userId)
          .set(userData, SetOptions(merge: true));

      // Varsayılan ayarları, aboneliği ve hakları oluştur
      final settingsDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();
      final data = settingsDoc.data();

      final updates = <String, dynamic>{};

      if (data?['settings'] == null) {
        final defaultSettings = UserSettings();
        updates['settings'] = defaultSettings.toMap();
      }

      if (data?['subscription'] == null) {
        // Varsayılan free abonelik
        final defaultSubscription = Subscription(
          type: SubscriptionType.free,
          startDate: DateTime.now(),
        );
        updates['subscription'] = defaultSubscription.toMap();
      }

      if (data?['credits'] == null) {
        // Varsayılan haklar (5 öğün + 5 soru)
        final defaultCredits = UserCredits();
        updates['credits'] = defaultCredits.toMap();
      }

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update(updates);
      }
    } catch (e) {
      throw Exception('Kullanıcı kaydı oluşturulamadı: $e');
    }
  }

  /// Kullanıcı ayarlarını kaydet
  Future<void> saveUserSettings({
    required String userId,
    required UserSettings settings,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'settings': settings.toMap(),
      });
    } catch (e) {
      throw Exception('Ayarlar kaydedilemedi: $e');
    }
  }

  /// Kullanıcı ayarlarını getir
  Future<UserSettings> getUserSettings(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (data?['settings'] != null) {
        return UserSettings.fromMap(data!['settings'] as Map<String, dynamic>);
      }
      return UserSettings();
    } catch (e) {
      return UserSettings();
    }
  }

  /// Kullanıcı bilgilerini getir
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Mevcut kullanıcı için users collection'ında kayıt var mı kontrol et
  Future<bool> userExists(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}
