import 'package:cloud_firestore/cloud_firestore.dart';

enum SubscriptionType { free, premium, premiumPlus }

class Subscription {
  Subscription({
    required this.type,
    required this.startDate,
    this.endDate,
    this.isActive = true,
  });

  final SubscriptionType type;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;

  bool get isPremium => type != SubscriptionType.free;
  bool get isPremiumPlus => type == SubscriptionType.premiumPlus;
  bool get isExpired {
    if (endDate == null) return false;
    return DateTime.now().isAfter(endDate!);
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'isActive': isActive,
    };
  }

  factory Subscription.fromMap(Map<String, dynamic> map) {
    return Subscription(
      type: SubscriptionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => SubscriptionType.free,
      ),
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (map['endDate'] as Timestamp?)?.toDate(),
      isActive: map['isActive'] as bool? ?? true,
    );
  }
}

class UserCredits {
  UserCredits({this.mealCredits = 5, this.aiQuestionCredits = 5});

  final int mealCredits;
  final int aiQuestionCredits;

  Map<String, dynamic> toMap() {
    return {
      'mealCredits': mealCredits,
      'aiQuestionCredits': aiQuestionCredits,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserCredits.fromMap(Map<String, dynamic> map) {
    return UserCredits(
      mealCredits: (map['mealCredits'] as num?)?.toInt() ?? 5,
      aiQuestionCredits: (map['aiQuestionCredits'] as num?)?.toInt() ?? 5,
    );
  }

  UserCredits copyWith({int? mealCredits, int? aiQuestionCredits}) {
    return UserCredits(
      mealCredits: mealCredits ?? this.mealCredits,
      aiQuestionCredits: aiQuestionCredits ?? this.aiQuestionCredits,
    );
  }
}
