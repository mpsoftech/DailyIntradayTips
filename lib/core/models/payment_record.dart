import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentSource { manual, razorpay }

class PaymentRecord {
  final String id;
  final String planName;
  final String price;
  final DateTime timestamp;
  final String status;
  final PaymentSource source;
  final String? transactionId;

  PaymentRecord({
    required this.id,
    required this.planName,
    required this.price,
    required this.timestamp,
    required this.status,
    required this.source,
    this.transactionId,
  });

  factory PaymentRecord.fromMembershipRequest(
      Map<String, dynamic> data, String id) {
    DateTime ts;
    final rawTs = data['timestamp'];
    if (rawTs is Timestamp) {
      ts = rawTs.toDate();
    } else {
      ts = DateTime.now();
    }

    return PaymentRecord(
      id: id,
      planName: data['planName'] ?? 'Unknown',
      price: data['price'] ?? '₹0',
      timestamp: ts,
      status: data['status'] ?? 'pending',
      source: PaymentSource.manual,
    );
  }

  factory PaymentRecord.fromRazorpayPayment(
      Map<String, dynamic> data, String id) {
    DateTime ts;
    final rawTs = data['createdAt'];
    if (rawTs is Timestamp) {
      ts = rawTs.toDate();
    } else {
      ts = DateTime.now();
    }

    return PaymentRecord(
      id: id,
      planName: data['plan'] ?? 'Unknown',
      price: data['amount']?.toString() ?? '₹0',
      timestamp: ts,
      status: data['status'] ?? 'completed',
      source: PaymentSource.razorpay,
      transactionId: data['paymentId'],
    );
  }
}
