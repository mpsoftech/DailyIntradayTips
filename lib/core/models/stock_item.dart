import 'quote.dart';

class StockItem {
  final String token;
  final String symbol;
  final String name;
  final bool isOption;
  final bool isHistory;
  final bool isTip;
  final Quote? quote;

  StockItem({
    required this.token,
    required this.symbol,
    required this.name,
    this.isOption = false,
    this.isHistory = false,
    this.isTip = false,
    this.quote,
  });

  StockItem copyWith({
    String? token,
    String? symbol,
    String? name,
    bool? isOption,
    bool? isHistory,
    bool? isTip,
    Quote? quote,
  }) {
    return StockItem(
      token: token ?? this.token,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      isOption: isOption ?? this.isOption,
      isHistory: isHistory ?? this.isHistory,
      isTip: isTip ?? this.isTip,
      quote: quote ?? this.quote,
    );
  }

  factory StockItem.fromJson(Map<String, dynamic> json) {
    return StockItem(
      token: json['token'] ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      isOption: json['isOption'] ?? false,
      isHistory: json['isHistory'] ?? false,
      isTip: json['isTip'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'symbol': symbol,
      'name': name,
      'isOption': isOption,
      'isHistory': isHistory,
      'isTip': isTip,
    };
  }
}
