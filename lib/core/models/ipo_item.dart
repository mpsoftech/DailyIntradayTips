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
  final String? totalSubscription;
  final double? gmpValue;
  final double? premiumPercentage;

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
    this.totalSubscription,
    this.gmpValue,
    this.premiumPercentage,
  });

  factory IpoItem.fromJson(Map<String, dynamic> json) {
    return IpoItem(
      id: json['id']?.toString() ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? '',
      isin: json['isin'],
      issueType: json['issue_type'],
      issueSize: (json['issue_size'] as num?)?.toDouble(),
      industry: json['industry'],
      minimumPrice: (json['minimum_price'] as num?)?.toDouble() ?? 0.0,
      maximumPrice: (json['maximum_price'] as num?)?.toDouble() ?? 0.0,
      biddingStartDate: json['bidding_start_date'] ?? '',
      biddingEndDate: json['bidding_end_date'] ?? '',
      totalSubscription: json['total_subscription']?.toString(),
      gmpValue: (json['gmp_value'] as num?)?.toDouble(),
      premiumPercentage: (json['premium_percentage'] as num?)?.toDouble(),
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
      'total_subscription': totalSubscription,
      'gmp_value': gmpValue,
      'premium_percentage': premiumPercentage,
    };
  }
}
