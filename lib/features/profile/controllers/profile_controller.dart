import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/user_service.dart';
import '../models/user_settings.dart';

final profileSettingsProvider =
    StateNotifierProvider<ProfileController, UserSettings>((ref) {
  return ProfileController();
});

class ProfileController extends StateNotifier<UserSettings> {
  ProfileController() : super(UserSettings()) {
    loadSettings();
  }

  final _userService = UserService();

  Future<void> loadSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final settings = await _userService.getUserSettings(user.uid);
      state = settings;
    } catch (e) {
      // Hata durumunda varsayılan ayarları kullan
      state = UserSettings();
    }
  }

  Future<void> updateSettings(UserSettings newSettings) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _userService.saveUserSettings(
        userId: user.uid,
        settings: newSettings,
      );
      state = newSettings;
    } catch (e) {
      throw Exception('Ayarlar güncellenemedi: $e');
    }
  }

  Future<void> updateCalorieGoal(int goal) async {
    final newSettings = state.copyWith(dailyCalorieGoal: goal);
    await updateSettings(newSettings);
  }

  Future<void> updateProteinGoal(double goal) async {
    final newSettings = state.copyWith(dailyProteinGoal: goal);
    await updateSettings(newSettings);
  }

  Future<void> updateCarbsGoal(double goal) async {
    final newSettings = state.copyWith(dailyCarbsGoal: goal);
    await updateSettings(newSettings);
  }

  Future<void> updateActivityLevel(ActivityLevel level) async {
    final newSettings = state.copyWith(activityLevel: level);
    await updateSettings(newSettings);
  }

  Future<void> updateNotifications(bool enabled) async {
    final newSettings = state.copyWith(notificationsEnabled: enabled);
    await updateSettings(newSettings);
  }
}

