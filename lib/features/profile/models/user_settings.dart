import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityLevel {
  sedentary('Hareketsiz', 'Çok az veya hiç egzersiz yapmıyorum'),
  light('Hafif', 'Haftada 1-3 gün hafif egzersiz'),
  moderate('Orta', 'Haftada 3-5 gün orta seviye egzersiz'),
  active('Aktif', 'Haftada 6-7 gün yoğun egzersiz'),
  veryActive('Çok Aktif', 'Günde 2 kez veya çok yoğun egzersiz');

  const ActivityLevel(this.label, this.description);
  final String label;
  final String description;
}

class UserSettings {
  UserSettings({
    this.dailyCalorieGoal = 2000,
    this.dailyProteinGoal = 150.0,
    this.dailyCarbsGoal = 250.0,
    this.activityLevel = ActivityLevel.moderate,
    this.notificationsEnabled = true,
    this.darkMode = true,
  });

  final int dailyCalorieGoal;
  final double dailyProteinGoal;
  final double dailyCarbsGoal;
  final ActivityLevel activityLevel;
  final bool notificationsEnabled;
  final bool darkMode;

  Map<String, dynamic> toMap() {
    return {
      'dailyCalorieGoal': dailyCalorieGoal,
      'dailyProteinGoal': dailyProteinGoal,
      'dailyCarbsGoal': dailyCarbsGoal,
      'activityLevel': activityLevel.name,
      'notificationsEnabled': notificationsEnabled,
      'darkMode': darkMode,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return UserSettings();
    }

    return UserSettings(
      dailyCalorieGoal: (map['dailyCalorieGoal'] as num?)?.toInt() ?? 2000,
      dailyProteinGoal: (map['dailyProteinGoal'] as num?)?.toDouble() ?? 150.0,
      dailyCarbsGoal: (map['dailyCarbsGoal'] as num?)?.toDouble() ?? 250.0,
      activityLevel: ActivityLevel.values.firstWhere(
        (level) => level.name == map['activityLevel'],
        orElse: () => ActivityLevel.moderate,
      ),
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      darkMode: map['darkMode'] as bool? ?? true,
    );
  }

  UserSettings copyWith({
    int? dailyCalorieGoal,
    double? dailyProteinGoal,
    double? dailyCarbsGoal,
    ActivityLevel? activityLevel,
    bool? notificationsEnabled,
    bool? darkMode,
  }) {
    return UserSettings(
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      dailyProteinGoal: dailyProteinGoal ?? this.dailyProteinGoal,
      dailyCarbsGoal: dailyCarbsGoal ?? this.dailyCarbsGoal,
      activityLevel: activityLevel ?? this.activityLevel,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}

