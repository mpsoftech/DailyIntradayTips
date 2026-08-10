import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String status;
  final String plan;
  final int coins;
  final String accuracy;
  final int picksFollowed;
  final DateTime? expiryDate;
  final DateTime? lastActive;
  final DateTime? lastSpinAt;
  final DateTime? lastDailyRewardAt;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.status,
    required this.plan,
    required this.coins,
    required this.accuracy,
    required this.picksFollowed,
    this.expiryDate,
    this.lastActive,
    this.lastSpinAt,
    this.lastDailyRewardAt,
    this.createdAt,
  });

  bool get isPremium =>
      status.toLowerCase() == 'premium' || status.toLowerCase() == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      name: json['name'] ?? 'Guest User',
      phone: json['phone'] ?? '0000000000',
      status: json['status'] ?? 'user',
      plan: json['plan'] ?? 'free',
      coins: json['coins'] ?? 0,
      accuracy: json['accuracy'] ?? '95%',
      picksFollowed: json['picksFollowed'] ?? 0,
      expiryDate: (json['expiryDate'] as Timestamp?)?.toDate(),
      lastActive: (json['lastActive'] as Timestamp?)?.toDate(),
      lastSpinAt: (json['lastSpinAt'] as Timestamp?)?.toDate(),
      lastDailyRewardAt: (json['lastDailyRewardAt'] as Timestamp?)?.toDate(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'status': status,
      'plan': plan,
      'coins': coins,
      'accuracy': accuracy,
      'picksFollowed': picksFollowed,
      'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
      'lastActive': lastActive != null ? Timestamp.fromDate(lastActive!) : null,
      'lastSpinAt': lastSpinAt != null ? Timestamp.fromDate(lastSpinAt!) : null,
      'lastDailyRewardAt': lastDailyRewardAt != null
          ? Timestamp.fromDate(lastDailyRewardAt!)
          : null,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }
}
