import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  static final LocaleService instance = LocaleService._internal();
  factory LocaleService() => instance;
  LocaleService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _localeKey = 'app_locale';
  static const String _hasSelectedLanguageKey = 'has_selected_language';
  
  // Locale değişikliklerini dinlemek için
  final ValueNotifier<Locale> _localeNotifier = ValueNotifier<Locale>(const Locale('tr', 'TR'));
  ValueNotifier<Locale> get localeNotifier => _localeNotifier;

  // Desteklenen diller
  static const List<Locale> supportedLocales = [
    Locale('tr', 'TR'), // Türkçe
    Locale('en', 'US'), // İngilizce
    Locale('de', 'DE'), // Almanca
    Locale('it', 'IT'), // İtalyanca
    Locale('fr', 'FR'), // Fransızca
  ];

  // Dil kodları ve isimleri
  static const Map<String, String> languageNames = {
    'tr': 'Türkçe',
    'en': 'English',
    'de': 'Deutsch',
    'it': 'Italiano',
    'fr': 'Français',
  };

  /// Kullanıcının dil tercihini kaydet
  Future<void> setLocale(String localeCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, localeCode);
    
    final newLocale = _localeFromCode(localeCode);
    _localeNotifier.value = newLocale;
    
    // Firebase'de de kaydet
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).update({
          'locale': localeCode,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // Firebase hatası kritik değil
      }
    }
  }

  /// Kaydedilmiş dil tercihini getir
  Future<Locale> getLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeCode = prefs.getString(_localeKey);
      
      if (localeCode != null) {
        final locale = _localeFromCode(localeCode);
        _localeNotifier.value = locale;
        return locale;
      }
      
      // Firebase'den kontrol et (sadece kullanıcı giriş yapmışsa)
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          final doc = await _firestore.collection('users').doc(user.uid).get();
          final firebaseLocale = doc.data()?['locale'] as String?;
          if (firebaseLocale != null) {
            await prefs.setString(_localeKey, firebaseLocale);
            final locale = _localeFromCode(firebaseLocale);
            _localeNotifier.value = locale;
            return locale;
          }
        } catch (e) {
          // Hata durumunda varsayılan dil
        }
      }
    } catch (e) {
      // Hata durumunda varsayılan dil
    }
    
    // Varsayılan olarak Türkçe
    final defaultLocale = const Locale('tr', 'TR');
    _localeNotifier.value = defaultLocale;
    return defaultLocale;
  }

  /// Kullanıcının dil seçimi yapıp yapmadığını kontrol et
  Future<bool> hasSelectedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_hasSelectedLanguageKey) ?? false;
    } catch (e) {
      // Hata durumunda false döndür (dil seçimi göster)
      return false;
    }
  }

  /// Dil seçimi yapıldığını işaretle
  Future<void> markLanguageSelected() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSelectedLanguageKey, true);
  }

  /// Dil kodundan Locale oluştur
  Locale _localeFromCode(String code) {
    switch (code) {
      case 'tr':
        return const Locale('tr', 'TR');
      case 'en':
        return const Locale('en', 'US');
      case 'de':
        return const Locale('de', 'DE');
      case 'it':
        return const Locale('it', 'IT');
      case 'fr':
        return const Locale('fr', 'FR');
      default:
        return const Locale('tr', 'TR');
    }
  }

  /// Locale'den dil kodu al
  String getLanguageCode(Locale locale) {
    return locale.languageCode;
  }

  /// Dil kodundan dil adı al
  String getLanguageName(String code) {
    return languageNames[code] ?? code;
  }
}

