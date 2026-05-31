import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meal_entry.dart';

final mealLogProvider =
    StateNotifierProvider<MealLogController, List<MealEntry>>((ref) {
  return MealLogController()..loadMeals();
});

class MealLogController extends StateNotifier<List<MealEntry>> {
  MealLogController() : super(const []);

  final _firestore = FirebaseFirestore.instance;

  Future<void> loadMeals() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      state = [];
      return;
    }

    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // users/{userId}/meals alt koleksiyonundan verileri çek
      // Timestamp filtrelemesi ve sıralama client-side'da yapılacak
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .get();

      final meals = <MealEntry>[];
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>?;
          if (data == null) continue;
          
          final meal = MealEntry.fromMap(doc.id, data);
          
          // Client-side'da bugünün verilerini filtrele
          if (meal.timestamp.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
              meal.timestamp.isBefore(endOfDay)) {
            meals.add(meal);
          }
        } catch (e) {
          // Tek bir öğün parse edilemezse atla
          debugPrint('Öğün parse hatası (${doc.id}): $e');
          continue;
        }
      }
      
      // Client-side'da timestamp'e göre sırala (en yeni önce)
      meals.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      state = meals;
    } catch (e) {
      // Hata durumunda boş liste döndür
      debugPrint('Öğün yükleme hatası: $e');
      state = [];
    }
  }

  Future<void> addMeal(MealEntry entry) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Kullanıcı giriş yapmamış');
    }

    try {
      final data = entry.toMap();

      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .add(data);
      
      // State'i güncelle
      final newEntry = MealEntry(
        id: docRef.id,
        title: entry.title,
        description: entry.description,
        timestamp: entry.timestamp,
        items: entry.items,
        totalCalories: entry.totalCalories,
        totalProtein: entry.totalProtein,
        totalCarbs: entry.totalCarbs,
        photoUrl: entry.photoUrl,
      );
      
      state = [newEntry, ...state];
    } catch (e) {
      throw Exception('Öğün kaydedilemedi: $e');
    }
  }

  Future<void> deleteMeal(String mealId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Kullanıcı giriş yapmamış');
    }

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .doc(mealId)
          .delete();
      state = state.where((meal) => meal.id != mealId).toList();
    } catch (e) {
      throw Exception('Öğün silinemedi: $e');
    }
  }
}

