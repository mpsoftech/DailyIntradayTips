import 'package:cloud_firestore/cloud_firestore.dart';

class IpoItem {
  final String id;
  final String symbol;
  final String name;
  final String status;
  final String? isin;
  final String? issueType;
  final double? issueSize;
  final String? industry;
  final double minimumPrice;
  final double maximumPrice;
  final String biddingStartDate;
  final String biddingEndDate;
  final String? listingDate;
  final String? totalSubscription;
  final double? gmpValue;
  final double? premiumPercentage;

  // New fields for Admin Management
  final String source; // 'api', 'admin', 'mixed'
  final Map<String, String> fieldOverrides; // fieldName -> 'api' or 'admin'
  final int profitScore;
  final String profitRating;
  final bool featured;
  final bool isGoodIpo;
  final int displayOrder;
  final DateTime? lastSyncAt;
  final DateTime? gmpUpdatedAt;

  IpoItem({
    required this.id,
    required this.symbol,
    required this.name,
    required this.status,
    this.isin,
    this.issueType,
    this.issueSize,
    this.industry,
    required this.minimumPrice,
    required this.maximumPrice,
    required this.biddingStartDate,
    required this.biddingEndDate,
    this.listingDate,
    this.totalSubscription,
    this.gmpValue,
    this.premiumPercentage,
    this.source = 'api',
    this.fieldOverrides = const {},
    this.profitScore = 0,
    this.profitRating = 'Weak',
    this.featured = false,
    this.isGoodIpo = false,
    this.displayOrder = 0,
    this.lastSyncAt,
    this.gmpUpdatedAt,
  });

  double get estListingPrice => maximumPrice + (gmpValue ?? 0.0);

  String get estGainText {
    if (gmpValue == null || maximumPrice == null || maximumPrice == 0) {
      return '-';
    }

    final gmpPercentage =
        (gmpValue!.toDouble() / maximumPrice!.toDouble()) * 100;

    return '₹${gmpValue!.toStringAsFixed(0)} '
        '(${gmpPercentage.toStringAsFixed(0)}%)';
  }

  int get profitPotentialRating {
    if (profitScore > 0) {
      if (profitScore >= 90) return 5;
      if (profitScore >= 75) return 4;
      if (profitScore >= 60) return 3;
      if (profitScore >= 40) return 2;
      return 1;
    }
    // Fallback to premium percentage logic
    final pp = premiumPercentage ?? 0.0;
    if (pp >= 50) return 5;
    if (pp >= 30) return 4;
    if (pp >= 15) return 3;
    if (pp >= 5) return 2;
    return 1;
  }

  String get profitPotentialLabel => profitRating;

  factory IpoItem.fromJson(Map<String, dynamic> json) {
    return IpoItem(
      id: (json['id'] ?? '').toString(),
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? '',
      isin: json['isin'],
      issueType: json['issue_type'] ?? json['issueType'],
      issueSize: (json['issue_size'] ?? json['issueSize'] as num?)?.toDouble(),
      industry: json['industry'],
      minimumPrice:
          (json['minimum_price'] ?? json['minimumPrice'] as num?)?.toDouble() ??
              0.0,
      maximumPrice:
          (json['maximum_price'] ?? json['maximumPrice'] as num?)?.toDouble() ??
              0.0,
      biddingStartDate:
          json['bidding_start_date'] ?? json['biddingStartDate'] ?? '',
      biddingEndDate: json['bidding_end_date'] ?? json['biddingEndDate'] ?? '',
      listingDate: json['listing_date'] ?? json['listingDate'],
      totalSubscription:
          (json['total_subscription'] ?? json['totalSubscription'])?.toString(),
      gmpValue: (json['gmp_value'] ?? json['gmpValue'] as num?)?.toDouble(),
      premiumPercentage:
          (json['premium_percentage'] ?? json['premiumPercentage'] as num?)
              ?.toDouble(),
      source: json['source'] ?? 'api',
      fieldOverrides: Map<String, String>.from(json['fieldOverrides'] ?? {}),
      profitScore: json['profitScore'] ?? 0,
      profitRating: json['profitRating'] ?? 'Weak',
      featured: json['featured'] ?? false,
      isGoodIpo: json['is_good_ipo'] ?? json['isGoodIpo'] ?? false,
      displayOrder: json['displayOrder'] ?? 0,
      lastSyncAt: (json['lastSyncAt'] as Timestamp?)?.toDate(),
      gmpUpdatedAt: (json['gmpUpdatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
      'status': status,
      'isin': isin,
      'issue_type': issueType,
      'issue_size': issueSize,
      'industry': industry,
      'minimum_price': minimumPrice,
      'maximum_price': maximumPrice,
      'bidding_start_date': biddingStartDate,
      'bidding_end_date': biddingEndDate,
      'listing_date': listingDate,
      'total_subscription': totalSubscription,
      'gmp_value': gmpValue,
      'premium_percentage': premiumPercentage,
      'source': source,
      'fieldOverrides': fieldOverrides,
      'profitScore': profitScore,
      'profitRating': profitRating,
      'featured': featured,
      'is_good_ipo': isGoodIpo,
      'displayOrder': displayOrder,
      'lastSyncAt': lastSyncAt != null ? Timestamp.fromDate(lastSyncAt!) : null,
      'gmpUpdatedAt':
          gmpUpdatedAt != null ? Timestamp.fromDate(gmpUpdatedAt!) : null,
    };
  }

  IpoItem copyWith({
    String? id,
    String? symbol,
    String? name,
    String? status,
    String? isin,
    String? issueType,
    double? issueSize,
    String? industry,
    double? minimumPrice,
    double? maximumPrice,
    String? biddingStartDate,
    String? biddingEndDate,
    String? listingDate,
    String? totalSubscription,
    double? gmpValue,
    double? premiumPercentage,
    String? source,
    Map<String, String>? fieldOverrides,
    int? profitScore,
    String? profitRating,
    bool? featured,
    bool? isGoodIpo,
    int? displayOrder,
    DateTime? lastSyncAt,
    DateTime? gmpUpdatedAt,
  }) {
    return IpoItem(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      status: status ?? this.status,
      isin: isin ?? this.isin,
      issueType: issueType ?? this.issueType,
      issueSize: issueSize ?? this.issueSize,
      industry: industry ?? this.industry,
      minimumPrice: minimumPrice ?? this.minimumPrice,
      maximumPrice: maximumPrice ?? this.maximumPrice,
      biddingStartDate: biddingStartDate ?? this.biddingStartDate,
      biddingEndDate: biddingEndDate ?? this.biddingEndDate,
      listingDate: listingDate ?? this.listingDate,
      totalSubscription: totalSubscription ?? this.totalSubscription,
      gmpValue: gmpValue ?? this.gmpValue,
      premiumPercentage: premiumPercentage ?? this.premiumPercentage,
      source: source ?? this.source,
      fieldOverrides: fieldOverrides ?? this.fieldOverrides,
      profitScore: profitScore ?? this.profitScore,
      profitRating: profitRating ?? this.profitRating,
      featured: featured ?? this.featured,
      isGoodIpo: isGoodIpo ?? this.isGoodIpo,
      displayOrder: displayOrder ?? this.displayOrder,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      gmpUpdatedAt: gmpUpdatedAt ?? this.gmpUpdatedAt,
    );
  }
}
