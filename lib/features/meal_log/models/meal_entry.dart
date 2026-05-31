import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MealItem {
  MealItem({
    required this.name,
    required this.amount,
    required this.size,
    required this.calories,
    this.protein = 0,
    this.carbs = 0,
  });

  final String name;
  final String amount;
  final String size;
  final int calories;
  final double protein; // gram cinsinden
  final double carbs; // gram cinsinden

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      'size': size,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
    };
  }

  factory MealItem.fromMap(Map<String, dynamic> map) {
    return MealItem(
      name: map['name'] as String? ?? '',
      amount: map['amount'] as String? ?? '',
      size: map['size'] as String? ?? 'Orta',
      calories: (map['calories'] as num?)?.toInt() ?? 0,
      protein: (map['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (map['carbs'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class MealEntry {
  MealEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.items,
    required this.totalCalories,
    this.photoUrl,
    this.totalProtein = 0.0,
    this.totalCarbs = 0.0,
  });

  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final List<MealItem> items;
  final int totalCalories;
  final double totalProtein; // gram cinsinden
  final double totalCarbs; // gram cinsinden
  final String? photoUrl;

  String get formattedTime => DateFormat('dd.MM – HH:mm').format(timestamp);

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
      'items': items.map((item) => item.toMap()).toList(),
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'photoUrl': photoUrl,
    };
  }

  factory MealEntry.fromMap(String id, Map<String, dynamic> map) {
    final items = (map['items'] as List<dynamic>?)
            ?.map((e) => MealItem.fromMap(e as Map<String, dynamic>))
            .toList() ??
        [];
    
    // Toplam protein ve karbonhidrat hesapla
    final totalProtein = items.fold<double>(
      0.0,
      (total, item) => total + item.protein,
    );
    final totalCarbs = items.fold<double>(
      0.0,
      (total, item) => total + item.carbs,
    );

    return MealEntry(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: items,
      totalCalories: (map['totalCalories'] as num?)?.toInt() ?? 0,
      totalProtein: (map['totalProtein'] as num?)?.toDouble() ?? totalProtein,
      totalCarbs: (map['totalCarbs'] as num?)?.toDouble() ?? totalCarbs,
      photoUrl: map['photoUrl'] as String?,
    );
  }
}

