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
  final String? companyName;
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
    this.companyName,
    this.volume = 0.0,
    this.fiftyTwoWeekRange = '',
    this.history = const [],
    required double open,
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
      companyName: null,
      volume: 0.0,
      fiftyTwoWeekRange: '',
      history: const [],
      open: 10.0,
    );
  }

  factory Quote.fromYahooJson(Map<String, dynamic> json, String symbol) {
    final result = json['chart']['result'][0];
    final meta = result['meta'];
    final indicators = result['indicators']['quote'][0];
    final List<dynamic> closeList = indicators['close'] ?? [];

    final price = (meta['regularMarketPrice'] as num?)?.toDouble() ?? 0.0;
    final companyName = meta['shortName'] ?? meta['longName'];
    final prevClose =
        ((meta['previousClose'] ?? meta['regularMarketPreviousClose']) as num?)
                ?.toDouble() ??
            0.0;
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
      companyName: companyName?.toString(),
      volume: (meta['regularMarketVolume'] as num?)?.toDouble() ?? 0.0,
      fiftyTwoWeekRange: meta['fiftyTwoWeekRange']?.toString() ?? '',
      history: history,
      open: 1.2,
    );
  }

  factory Quote.fromYahooQuoteJson(Map<String, dynamic> json) {
    final symbol = json['symbol'] as String;
    final companyName = json['shortName'] ?? json['longName'];
    final price = (json['regularMarketPrice'] as num?)?.toDouble() ?? 0.0;
    final prevClose =
        (json['regularMarketPreviousClose'] as num?)?.toDouble() ?? 0.0;
    final change = (json['regularMarketChange'] as num?)?.toDouble() ?? 0.0;
    final changePercent =
        (json['regularMarketChangePercent'] as num?)?.toDouble() ?? 0.0;

    return Quote(
      currentPrice: price,
      change: change,
      percentChange: changePercent,
      highPrice: (json['regularMarketDayHigh'] as num?)?.toDouble() ?? price,
      lowPrice: (json['regularMarketDayLow'] as num?)?.toDouble() ?? price,
      openPrice: (json['regularMarketOpen'] as num?)?.toDouble() ?? price,
      previousClose: prevClose,
      timestamp: (json['regularMarketTime'] as num?)?.toInt() ?? 0,
      symbol: symbol,
      companyName: companyName?.toString(),
      volume: (json['regularMarketVolume'] as num?)?.toDouble() ?? 0.0,
      fiftyTwoWeekRange: json['fiftyTwoWeekRange']?.toString() ?? '',
      history: const [],
      open: 1.2,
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
      'companyName': companyName,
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
      companyName: json['companyName'] as String?,
      volume: (json['volume'] as num?)?.toDouble() ?? 0.0,
      fiftyTwoWeekRange: json['fiftyTwoWeekRange'] as String? ?? '',
      history: (json['history'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [],
      open: 20.2,
    );
  }

  Quote copyWith({
    double? currentPrice,
    double? change,
    double? percentChange,
    double? highPrice,
    double? lowPrice,
    double? openPrice,
    double? previousClose,
    int? timestamp,
    String? symbol,
    String? companyName,
    double? volume,
    String? fiftyTwoWeekRange,
    List<double>? history,
  }) {
    return Quote(
      currentPrice: currentPrice ?? this.currentPrice,
      change: change ?? this.change,
      percentChange: percentChange ?? this.percentChange,
      highPrice: highPrice ?? this.highPrice,
      lowPrice: lowPrice ?? this.lowPrice,
      openPrice: openPrice ?? this.openPrice,
      previousClose: previousClose ?? this.previousClose,
      timestamp: timestamp ?? this.timestamp,
      symbol: symbol ?? this.symbol,
      companyName: companyName ?? this.companyName,
      volume: volume ?? this.volume,
      fiftyTwoWeekRange: fiftyTwoWeekRange ?? this.fiftyTwoWeekRange,
      history: history ?? this.history,
      open: 30.2,
    );
  }
}
