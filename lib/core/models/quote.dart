class Quote {
  final double currentPrice;
  final double change;
  final double percentChange;
  final double highPrice;
  final double lowPrice;
  final double openPrice;
  final double previousClose;
  final int timestamp;
  final String symbol;
  final double volume;
  final String fiftyTwoWeekRange;
  final List<double> history;

  Quote({
    required this.currentPrice,
    required this.change,
    required this.percentChange,
    required this.highPrice,
    required this.lowPrice,
    required this.openPrice,
    required this.previousClose,
    required this.timestamp,
    required this.symbol,
    this.volume = 0.0,
    this.fiftyTwoWeekRange = '',
    this.history = const [],
  });

  factory Quote.empty(String symbol) {
    return Quote(
      currentPrice: 0.0,
      change: 0.0,
      percentChange: 0.0,
      highPrice: 0.0,
      lowPrice: 0.0,
      openPrice: 0.0,
      previousClose: 0.0,
      timestamp: 0,
      symbol: symbol,
      volume: 0.0,
      fiftyTwoWeekRange: '',
      history: const [],
    );
  }

  factory Quote.fromYahooJson(Map<String, dynamic> json, String symbol) {
    final result = json['chart']['result'][0];
    final meta = result['meta'];
    final indicators = result['indicators']['quote'][0];
    final List<dynamic> closeList = indicators['close'] ?? [];

    final price = (meta['regularMarketPrice'] as num?)?.toDouble() ?? 0.0;
    final prevClose = (meta['previousClose'] as num?)?.toDouble() ?? 0.0;
    final change = price - prevClose;
    final changePercent = prevClose != 0.0 ? (change / prevClose) * 100 : 0.0;

    final history = closeList
        .where((e) => e != null)
        .map((e) => (e as num).toDouble())
        .toList();

    return Quote(
      currentPrice: price,
      change: change,
      percentChange: changePercent,
      highPrice: (meta['regularMarketDayHigh'] as num?)?.toDouble() ?? price,
      lowPrice: (meta['regularMarketDayLow'] as num?)?.toDouble() ?? price,
      openPrice: (meta['regularMarketOpen'] as num?)?.toDouble() ?? price,
      previousClose: prevClose,
      timestamp: (meta['regularMarketTime'] as num?)?.toInt() ?? 0,
      symbol: symbol,
      volume: (meta['regularMarketVolume'] as num?)?.toDouble() ?? 0.0,
      fiftyTwoWeekRange: meta['fiftyTwoWeekRange']?.toString() ?? '',
      history: history,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPrice': currentPrice,
      'change': change,
      'percentChange': percentChange,
      'highPrice': highPrice,
      'lowPrice': lowPrice,
      'openPrice': openPrice,
      'previousClose': previousClose,
      'timestamp': timestamp,
      'symbol': symbol,
      'volume': volume,
      'fiftyTwoWeekRange': fiftyTwoWeekRange,
      'history': history,
    };
  }

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      currentPrice: (json['currentPrice'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      percentChange: (json['percentChange'] as num).toDouble(),
      highPrice: (json['highPrice'] as num).toDouble(),
      lowPrice: (json['lowPrice'] as num).toDouble(),
      openPrice: (json['openPrice'] as num).toDouble(),
      previousClose: (json['previousClose'] as num).toDouble(),
      timestamp: (json['timestamp'] as num).toInt(),
      symbol: json['symbol'] as String,
      volume: (json['volume'] as num?)?.toDouble() ?? 0.0,
      fiftyTwoWeekRange: json['fiftyTwoWeekRange'] as String? ?? '',
      history: (json['history'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [],
    );
  }
}
