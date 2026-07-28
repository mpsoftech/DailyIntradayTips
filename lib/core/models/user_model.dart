class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String status;
  final String plan;
  final int coins;
  final String accuracy;
  final int picksFollowed;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.status,
    required this.plan,
    required this.coins,
    required this.accuracy,
    required this.picksFollowed,
  });

  bool get isPremium => plan.toLowerCase() == 'premium' || status.toLowerCase() == 'admin';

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
    };
  }
}
