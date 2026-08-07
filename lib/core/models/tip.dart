import 'package:cloud_firestore/cloud_firestore.dart';

class Tip {
  final String company;
  final String bs; // Buy/Sell
  final String buyPrice;
  final String sellRate;
  final List<String> price; // Targets
  final String? stopLoss;
  final String? time;
  final String? category; // Long Term, Short Term, Intraday, Special
  final int views;
  final int updatedAt;
  final bool targetDone;

  Tip({
    required this.company,
    required this.bs,
    required this.buyPrice,
    required this.sellRate,
    required this.price,
    this.stopLoss,
    this.time,
    this.category,
    this.views = 0,
    this.updatedAt = 0,
    this.targetDone = false,
  });

  String get formattedViews {
    if (views >= 1000000) {
      return '${(views / 1000000).toStringAsFixed(1)}M';
    } else if (views >= 1000) {
      return '${(views / 1000).toStringAsFixed(1)}K';
    }
    return views.toString();
  }

  factory Tip.fromJson(Map<String, dynamic> json) {
    // Handle Firestore Timestamp if present
    int updatedAtVal = 0;
    if (json['updatedAt'] != null) {
      final val = json['updatedAt'];
      if (val is int) {
        updatedAtVal = val;
      } else if (val is Timestamp) {
        updatedAtVal = val.millisecondsSinceEpoch;
      } else if (val is String) {
        updatedAtVal = int.tryParse(val) ?? 0;
      }
    }

    // Handle targetDone safely
    bool targetDoneVal = false;
    if (json['targetDone'] != null) {
      final val = json['targetDone'];
      if (val is bool) {
        targetDoneVal = val;
      } else if (val is String) {
        targetDoneVal = val.toLowerCase() == 'true';
      } else if (val is int) {
        targetDoneVal = val == 1;
      }
    }

    return Tip(
      company: json['company'] ?? '',
      bs: json['bs'] ?? '',
      buyPrice: json['buyPrice'] ?? '',
      sellRate: json['sellRate'] ?? '',
      price: (json['price'] as List?)?.map((e) => e.toString()).toList() ?? [],
      stopLoss: json['stopLoss'],
      time: json['time'],
      category: json['category'],
      views: json['views'] ?? 0,
      updatedAt: updatedAtVal,
      targetDone: targetDoneVal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company': company,
      'bs': bs,
      'buyPrice': buyPrice,
      'sellRate': sellRate,
      'price': price,
      'stopLoss': stopLoss,
      'time': time,
      'category': category,
      'views': views,
      'updatedAt': updatedAt,
      'targetDone': targetDone,
    };
  }
}
