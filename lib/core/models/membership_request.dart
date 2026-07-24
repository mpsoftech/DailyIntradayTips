import 'package:cloud_firestore/cloud_firestore.dart';

class MembershipRequest {
  final String id;
  final String uid;
  final String userName;
  final String phone;
  final String planName;
  final String price;
  final DateTime timestamp;
  final String status; // pending, approved, rejected

  MembershipRequest({
    required this.id,
    required this.uid,
    required this.userName,
    required this.phone,
    required this.planName,
    required this.price,
    required this.timestamp,
    this.status = 'pending',
  });

  factory MembershipRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MembershipRequest(
      id: doc.id,
      uid: data['uid'] ?? '',
      userName: data['userName'] ?? '',
      phone: data['phone'] ?? '',
      planName: data['planName'] ?? '',
      price: data['price'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'userName': userName,
      'phone': phone,
      'planName': planName,
      'price': price,
      'timestamp': FieldValue.serverTimestamp(),
      'status': status,
    };
  }
}
