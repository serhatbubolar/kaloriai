import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../meal_log/models/meal_entry.dart';
import '../../../core/services/user_service.dart';
import '../../profile/models/user_settings.dart';

final statisticsProvider = FutureProvider<StatisticsData>((ref) async {
  final controller = StatisticsController();

  // Kullanıcı hedeflerini Firestore'dan doğrudan çek
  final user = FirebaseAuth.instance.currentUser;
  UserSettings settings = UserSettings(); // default values
  if (user != null) {
    try {
      final userService = UserService();
      settings = await userService.getUserSettings(user.uid);
      debugPrint(
        'Hedefler yüklendi: kalori=${settings.dailyCalorieGoal}, protein=${settings.dailyProteinGoal}, carbs=${settings.dailyCarbsGoal}',
      );
    } catch (e) {
      debugPrint('Hedefler yüklenirken hata: $e');
    }
  }

  return await controller.loadStatistics(
    targetCalories: settings.dailyCalorieGoal,
    targetProtein: settings.dailyProteinGoal,
    targetCarbs: settings.dailyCarbsGoal,
  );
});

class StatisticsController {
  final _firestore = FirebaseFirestore.instance;

  Future<StatisticsData> loadStatistics({
    int? targetCalories,
    double? targetProtein,
    double? targetCarbs,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return StatisticsData.empty();
    }

    try {
      // Son 7 günün verilerini çek
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      final startOfWeek = DateTime(weekAgo.year, weekAgo.month, weekAgo.day);
      final endOfWeek = DateTime(
        now.year,
        now.month,
        now.day,
      ).add(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .get();

      final allMeals = <MealEntry>[];
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>?;
          if (data == null) continue;

          final meal = MealEntry.fromMap(doc.id, data);
          allMeals.add(meal);
        } catch (e) {
          debugPrint('İstatistik parse hatası (${doc.id}): $e');
          continue;
        }
      }

      // Son 7 günün verilerini filtrele
      final weekMeals = allMeals.where((meal) {
        return meal.timestamp.isAfter(
              startOfWeek.subtract(const Duration(seconds: 1)),
            ) &&
            meal.timestamp.isBefore(endOfWeek);
      }).toList();

      // Önceki hafta için (8-14 gün önce)
      final twoWeeksAgo = now.subtract(const Duration(days: 14));
      final startOfPreviousWeek = DateTime(
        twoWeeksAgo.year,
        twoWeeksAgo.month,
        twoWeeksAgo.day,
      );
      final previousWeekMeals = allMeals.where((meal) {
        return meal.timestamp.isAfter(
              startOfPreviousWeek.subtract(const Duration(seconds: 1)),
            ) &&
            meal.timestamp.isBefore(startOfWeek);
      }).toList();

      // Toplamları hesapla
      final totalCalories = weekMeals.fold<int>(
        0,
        (total, meal) => total + meal.totalCalories,
      );
      final totalProtein = weekMeals.fold<double>(
        0.0,
        (total, meal) => total + meal.totalProtein,
      );
      final totalCarbs = weekMeals.fold<double>(
        0.0,
        (total, meal) => total + meal.totalCarbs,
      );

      final previousCalories = previousWeekMeals.fold<int>(
        0,
        (total, meal) => total + meal.totalCalories,
      );

      // Yüzde değişim hesapla
      double? caloriesChange;
      if (previousCalories > 0) {
        caloriesChange =
            ((totalCalories - previousCalories) / previousCalories) * 100;
      }

      // En çok tüketilen öğün
      final mealTitles = <String, int>{};
      for (final meal in weekMeals) {
        mealTitles[meal.title] = (mealTitles[meal.title] ?? 0) + 1;
      }
      final mostConsumed = mealTitles.entries.isNotEmpty
          ? mealTitles.entries.reduce((a, b) => a.value > b.value ? a : b).key
          : null;

      // En verimli gün (en çok kalori)
      final dailyCalories = <DateTime, int>{};
      for (final meal in weekMeals) {
        final day = DateTime(
          meal.timestamp.year,
          meal.timestamp.month,
          meal.timestamp.day,
        );
        dailyCalories[day] = (dailyCalories[day] ?? 0) + meal.totalCalories;
      }
      final bestDay = dailyCalories.entries.isNotEmpty
          ? dailyCalories.entries
                .reduce((a, b) => a.value > b.value ? a : b)
                .key
          : null;

      return StatisticsData(
        totalCalories: totalCalories,
        totalProtein: totalProtein,
        totalCarbs: totalCarbs,
        caloriesChange: caloriesChange,
        mostConsumedMeal: mostConsumed,
        bestDay: bestDay,
        targetCalories: targetCalories,
        targetProtein: targetProtein,
        targetCarbs: targetCarbs,
      );
    } catch (e) {
      debugPrint('İstatistik yükleme hatası: $e');
      return StatisticsData.empty();
    }
  }
}

class StatisticsData {
  StatisticsData({
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    this.caloriesChange,
    this.mostConsumedMeal,
    this.bestDay,
    this.targetCalories,
    this.targetProtein,
    this.targetCarbs,
  });

  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double? caloriesChange;
  final String? mostConsumedMeal;
  final DateTime? bestDay;

  // Hedef değerler - kullanıcı ayarlarından alınacak
  final int? targetCalories;
  final double? targetProtein;
  final double? targetCarbs;

  factory StatisticsData.empty() {
    return StatisticsData(totalCalories: 0, totalProtein: 0.0, totalCarbs: 0.0);
  }

  double get caloriesProgress {
    if (targetCalories == null || targetCalories == 0) {
      debugPrint('Kalori hedefi null veya 0: $targetCalories');
      return 0.0;
    }
    final progress = totalCalories.toDouble() / targetCalories!;
    debugPrint('Kalori progress: $totalCalories / $targetCalories = $progress');
    return progress.clamp(0.0, 1.0);
  }

  double get proteinProgress {
    if (targetProtein == null || targetProtein == 0) {
      debugPrint('Protein hedefi null veya 0: $targetProtein');
      return 0.0;
    }
    final progress = totalProtein / targetProtein!;
    debugPrint('Protein progress: $totalProtein / $targetProtein = $progress');
    return progress.clamp(0.0, 1.0);
  }

  double get carbsProgress {
    if (targetCarbs == null || targetCarbs == 0) {
      debugPrint('Karbonhidrat hedefi null veya 0: $targetCarbs');
      return 0.0;
    }
    final progress = totalCarbs / targetCarbs!;
    debugPrint('Karbonhidrat progress: $totalCarbs / $targetCarbs = $progress');
    return progress.clamp(0.0, 1.0);
  }

  String get caloriesChangeText {
    if (caloriesChange == null) return 'İlk hafta';
    final change = caloriesChange!.abs();
    final sign = caloriesChange! > 0 ? '+' : '-';
    return 'Geçen haftaya göre $sign${change.toStringAsFixed(0)}%';
  }

  String get proteinProgressText {
    final percentage = (proteinProgress * 100).toStringAsFixed(0);
    return 'Hedefin %$percentage\'si';
  }

  String get carbsProgressText {
    final percentage = (carbsProgress * 100).toStringAsFixed(0);
    return 'Hedefin %$percentage\'si';
  }

  String? get bestDayText {
    if (bestDay == null) return null;
    final days = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    return 'En verimli gün: ${days[bestDay!.weekday - 1]}';
  }
}
