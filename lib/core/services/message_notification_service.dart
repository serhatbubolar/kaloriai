import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MessageNotificationService {
  static final MessageNotificationService instance =
      MessageNotificationService._internal();
  factory MessageNotificationService() => instance;
  MessageNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot>? _messagesSubscription;
  final Set<String> _shownMessageIds = {};
  DateTime? _appStartTime;

  /// Bildirim servisini başlat
  Future<void> initialize() async {
    try {
      _appStartTime = DateTime.now();

      // Android ayarları
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );

      // iOS ayarları
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized == false) {
        debugPrint('Bildirim servisi başlatılamadı');
        return;
      }

      // Android için bildirim kanalı oluştur
      const androidChannel = AndroidNotificationChannel(
        'kaloriai_messages',
        'Kaloriai Mesajları',
        description: 'Admin mesajları ve bildirimler',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(androidChannel);

      // Android 13+ için bildirim izni iste
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        await androidPlugin.requestNotificationsPermission();
      }

      debugPrint('✅ Bildirim servisi başlatıldı');

      // Mesajları dinlemeye başla
      _startListening();
    } catch (e) {
      debugPrint('❌ Bildirim servisi başlatma hatası: $e');
    }
  }

  /// Mesajları dinlemeye başla
  void _startListening() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Kullanıcı giriş yapmadıysa auth state değişikliğini dinle
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          _listenToMessages(user.uid);
        } else {
          _messagesSubscription?.cancel();
          _messagesSubscription = null;
        }
      });
      return;
    }

    _listenToMessages(user.uid);
  }

  /// Kullanıcının mesajlarını dinle
  void _listenToMessages(String userId) {
    _messagesSubscription?.cancel();

    debugPrint('📱 Mesajlar dinleniyor: $userId');

    _messagesSubscription = _firestore
        .collection('users')
        .doc(userId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .listen(
          (snapshot) {
            if (snapshot.docs.isEmpty) return;

            for (final doc in snapshot.docs) {
              final messageId = doc.id;
              final data = doc.data();
              final title = data['title'] as String? ?? 'Yeni Mesaj';
              final body = data['body'] as String? ?? '';
              final createdAt = data['createdAt'] as Timestamp?;
              final type = data['type'] as String?;

              // Eğer createdAt yoksa atla
              if (createdAt == null) continue;

              final messageDate = createdAt.toDate();
              final now = DateTime.now();
              final difference = now.difference(messageDate);

              // Zamanlanmış mesajlar için özel kontrol
              // Zamanlanmış mesajlar zamanı geldiğinde gönderilir, bu yüzden daha esnek kontrol yap
              if (type == 'scheduled') {
                // Zamanlanmış mesajlar için: son 5 dakika içinde gönderilmişse göster
                // Bu, zamanlanmış mesajların zamanı geldiğinde gönderildiğini garanti eder
                if (difference.inMinutes > 5 || difference.isNegative) {
                  continue;
                }

                // Zamanlanmış mesajlar için duplicate kontrolü: title + body + zaman kombinasyonu
                // Aynı içerik ve zamanlı mesajları tekrar gösterme (mesaj ID'sinden önce kontrol et)
                // Dakika bazında kontrol yaparak aynı dakikada gönderilen mesajları tekrar gösterme
                final messageKey =
                    'scheduled_${title}_${body}_${messageDate.millisecondsSinceEpoch ~/ 60000}';
                if (_shownMessageIds.contains(messageKey)) {
                  debugPrint('⚠️ Duplicate zamanlanmış mesaj atlandı: $title');
                  continue;
                }
                // Önce messageKey'i ekle, sonra bildirimi göster
                _shownMessageIds.add(messageKey);
              } else {
                // Normal mesajlar için: mesaj ID kontrolü
                if (_shownMessageIds.contains(messageId)) {
                  continue;
                }

                // Normal mesajlar için: sadece uygulama açıldıktan sonra gelen mesajları göster
                if (_appStartTime != null &&
                    messageDate.isBefore(_appStartTime!)) {
                  continue;
                }

                // Çok eski mesajları atla (1 saatten eski)
                if (difference.inHours > 1) continue;
              }

              // Bildirimi göster
              _showNotification(messageId, title, body);

              // Mesaj ID'sini de kaydet (normal mesajlar için)
              if (type != 'scheduled') {
                _shownMessageIds.add(messageId);
              }

              debugPrint('🔔 Bildirim gösterildi: $title');
            }
          },
          onError: (error) {
            debugPrint('❌ Mesaj dinleme hatası: $error');
          },
        );
  }

  /// Bildirim göster
  Future<void> _showNotification(
    String messageId,
    String title,
    String body,
  ) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'kaloriai_messages',
        'Kaloriai Mesajları',
        channelDescription: 'Admin mesajları ve bildirimler',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        messageId.hashCode,
        title,
        body,
        notificationDetails,
      );
    } catch (e) {
      debugPrint('❌ Bildirim gösterilemedi: $e');
    }
  }

  /// Bildirime tıklandığında
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('🔔 Bildirime tıklandı: ${response.id}');
  }

  /// Temizlik
  void dispose() {
    _messagesSubscription?.cancel();
    _shownMessageIds.clear();
  }
}
