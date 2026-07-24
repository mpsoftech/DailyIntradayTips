class IpoDetail {
  final String id;
  final String symbol;
  final String name;
  final String status;
  final String isin;
  final String issueType;
  final double issueSize;
  final String? industry;
  final double minimumPrice;
  final double maximumPrice;
  final String biddingStartDate;
  final String biddingEndDate;
  final String dailyStartTime;
  final String dailyEndTime;
  final double faceValue;
  final double tickSize;
  final int lotSize;
  final int minimumQuantity;
  final double cutOffPrice;
  final double? listingPrice;
  final String listingExchange;
  final String? rhpUrl;
  final String? drhpUrl;
  final IpoTimeline timeline;
  final RegistrarInfo registrarInfo;
  final String? totalSubscription;
  final double? gmpValue;
  final double? premiumPercentage;

  IpoDetail({
    required this.id,
    required this.symbol,
    required this.name,
    required this.status,
    required this.isin,
    required this.issueType,
    required this.issueSize,
    this.industry,
    required this.minimumPrice,
    required this.maximumPrice,
    required this.biddingStartDate,
    required this.biddingEndDate,
    required this.dailyStartTime,
    required this.dailyEndTime,
    required this.faceValue,
    required this.tickSize,
    required this.lotSize,
    required this.minimumQuantity,
    required this.cutOffPrice,
    this.listingPrice,
    required this.listingExchange,
    this.rhpUrl,
    this.drhpUrl,
    required this.timeline,
    required this.registrarInfo,
    this.totalSubscription,
    this.gmpValue,
    this.premiumPercentage,
  });

  factory IpoDetail.fromJson(Map<String, dynamic> json) {
    return IpoDetail(
      id: json['id'] ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? '',
      isin: json['isin'] ?? '',
      issueType: json['issue_type'] ?? '',
      issueSize: (json['issue_size'] as num?)?.toDouble() ?? 0.0,
      industry: json['industry'],
      minimumPrice: (json['minimum_price'] as num?)?.toDouble() ?? 0.0,
      maximumPrice: (json['maximum_price'] as num?)?.toDouble() ?? 0.0,
      biddingStartDate: json['bidding_start_date'] ?? '',
      biddingEndDate: json['bidding_end_date'] ?? '',
      dailyStartTime: json['daily_start_time'] ?? '',
      dailyEndTime: json['daily_end_time'] ?? '',
      faceValue: (json['face_value'] as num?)?.toDouble() ?? 0.0,
      tickSize: (json['tick_size'] as num?)?.toDouble() ?? 0.0,
      lotSize: json['lot_size'] ?? 0,
      minimumQuantity: json['minimum_quantity'] ?? 0,
      cutOffPrice: (json['cut_off_price'] as num?)?.toDouble() ?? 0.0,
      listingPrice: (json['listing_price'] as num?)?.toDouble(),
      listingExchange: json['listing_exchange'] ?? '',
      rhpUrl: json['rhp_url'],
      drhpUrl: json['drhp_url'],
      timeline: IpoTimeline.fromJson(json['timeline'] ?? {}),
      registrarInfo: RegistrarInfo.fromJson(json['registrar_info'] ?? {}),
      totalSubscription: json['total_subscription']?.toString(),
      gmpValue: (json['gmp_value'] as num?)?.toDouble(),
      premiumPercentage: (json['premium_percentage'] as num?)?.toDouble(),
    );
  }
}

class IpoTimeline {
  final String? preApplyStartDate;
  final String? applicationStartDate;
  final String? applicationEndDate;
  final String? allotmentStartDate;
  final String? allotmentDate;
  final String? refundInitiationDate;
  final String? listingDate;
  final String? mandateEndDate;

  IpoTimeline({
    this.preApplyStartDate,
    this.applicationStartDate,
    this.applicationEndDate,
    this.allotmentStartDate,
    this.allotmentDate,
    this.refundInitiationDate,
    this.listingDate,
    this.mandateEndDate,
  });

  factory IpoTimeline.fromJson(Map<String, dynamic> json) {
    return IpoTimeline(
      preApplyStartDate: json['pre_apply_start_date'],
      applicationStartDate: json['application_start_date'],
      applicationEndDate: json['application_end_date'],
      allotmentStartDate: json['allotment_start_date'],
      allotmentDate: json['allotment_date'],
      refundInitiationDate: json['refund_initiation_date'],
      listingDate: json['listing_date'],
      mandateEndDate: json['mandate_end_date'],
    );
  }
}

class RegistrarInfo {
  final String? name;
  final String? email;
  final String? contactName;
  final String? contactNumber;
  final String? website;
  final String? registrar;

  RegistrarInfo({
    this.name,
    this.email,
    this.contactName,
    this.contactNumber,
    this.website,
    this.registrar,
  });

  factory RegistrarInfo.fromJson(Map<String, dynamic> json) {
    return RegistrarInfo(
      name: json['name'],
      email: json['email'],
      contactName: json['contact_name'],
      contactNumber: json['contact_number'],
      website: json['website'],
      registrar: json['registrar'],
    );
  }
}
