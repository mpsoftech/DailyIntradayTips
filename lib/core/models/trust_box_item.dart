import 'package:cloud_firestore/cloud_firestore.dart';

class TrustBoxItem {
  final String id;
  final String message; // Used for amount (e.g., +2450)
  final String status; // e.g., "Verified Profit"
  final String date; // Unix timestamp in seconds (String)
  final String type; // "image" or "text"
  final String? imgUrl;
  final int? width;
  final int? height;

  TrustBoxItem({
    required this.id,
    required this.message,
    required this.status,
    required this.date,
    required this.type,
    this.imgUrl,
    this.width,
    this.height,
  });

  factory TrustBoxItem.fromJson(Map<String, dynamic> json) {
    return TrustBoxItem(
      id: json['id'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? '',
      date: json['date'] ?? '',
      type: json['type'] ?? 'text',
      imgUrl: json['imgUrl'],
      width: json['width'],
      height: json['height'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'status': status,
      'date': date,
      'type': type,
      'imgUrl': imgUrl,
      'width': width,
      'height': height,
    };
  }

  DateTime get dateTime {
    final seconds = int.tryParse(date) ?? 0;
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  }
}
