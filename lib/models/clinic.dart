import 'package:healthcare_saas/config/constants.dart';

class Clinic {
  final String id;
  final String name;
  final SubscriptionStatus subscriptionStatus;
  final DateTime createdAt;

  Clinic({
    required this.id,
    required this.name,
    required this.subscriptionStatus,
    required this.createdAt,
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    return Clinic(
      id: json['id'] as String,
      name: json['name'] as String,
      subscriptionStatus:
          SubscriptionStatus.fromString(json['subscription_status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'subscription_status': subscriptionStatus.value,
    };
  }

  Clinic copyWith({
    String? id,
    String? name,
    SubscriptionStatus? subscriptionStatus,
    DateTime? createdAt,
  }) {
    return Clinic(
      id: id ?? this.id,
      name: name ?? this.name,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
