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
    );
  }

  factory Quote.fromYahooJson(Map<String, dynamic> json, String symbol) {
    final result = json['chart']['result'][0];
    final meta = result['meta'];

    final price = (meta['regularMarketPrice'] as num?)?.toDouble() ?? 0.0;
    final prevClose = (meta['previousClose'] as num?)?.toDouble() ?? 0.0;
    final change = price - prevClose;
    final changePercent = prevClose != 0.0 ? (change / prevClose) * 100 : 0.0;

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
    );
  }
}
