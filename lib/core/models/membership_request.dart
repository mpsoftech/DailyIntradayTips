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
  final String? imageUrl;
  final DateTime? expiryDate;

  String? get paymentScreenshot => imageUrl;

  MembershipRequest({
    required this.id,
    required this.uid,
    required this.userName,
    required this.phone,
    required this.planName,
    required this.price,
    required this.timestamp,
    this.status = 'pending',
    this.imageUrl,
    this.expiryDate,
  });

  factory MembershipRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    DateTime timestamp;
    try {
      final ts = data['timestamp'];
      if (ts is Timestamp) {
        timestamp = ts.toDate();
      } else if (ts is int) {
        // Handle seconds or milliseconds epoch
        timestamp = DateTime.fromMillisecondsSinceEpoch(
            ts < 10000000000 ? ts * 1000 : ts);
      } else if (ts is String) {
        timestamp = DateTime.tryParse(ts) ?? DateTime.now();
      } else {
        timestamp = DateTime.now();
      }
    } catch (e) {
      timestamp = DateTime.now();
    }

    return MembershipRequest(
      id: doc.id,
      uid: data['uid'] ?? '',
      userName: data['userName'] ?? '',
      phone: data['phone'] ?? '',
      planName: data['planName'] ?? '',
      price: data['price'] ?? '',
      timestamp: timestamp,
      status: data['status'] ?? 'pending',
      imageUrl: data['imageUrl'],
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate(),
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
      'imageUrl': imageUrl,
      'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
    };
  }
}
