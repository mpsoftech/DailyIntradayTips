class Tip {
  final String company;
  final String bs; // Buy/Sell
  final String buyPrice;
  final String sellRate;
  final List<String> price; // Targets
  final String? stopLoss;
  final String? time;
  final String? category; // Long Term, Short Term, Intraday, Special

  Tip({
    required this.company,
    required this.bs,
    required this.buyPrice,
    required this.sellRate,
    required this.price,
    this.stopLoss,
    this.time,
    this.category,
  });

  factory Tip.fromJson(Map<String, dynamic> json) {
    return Tip(
      company: json['company'] ?? '',
      bs: json['bs'] ?? '',
      buyPrice: json['buyPrice'] ?? '',
      sellRate: json['sellRate'] ?? '',
      price: (json['price'] as List?)?.map((e) => e.toString()).toList() ?? [],
      stopLoss: json['stopLoss'],
      time: json['time'],
      category: json['category'],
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
    };
  }
}
