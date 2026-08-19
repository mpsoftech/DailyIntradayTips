import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../core/models/quote.dart';
import '../../core/network/market_data_service.dart';
import '../home/home_provider.dart';

class MarketMoversState {
  final List<Quote> gainers;
  final List<Quote> losers;
  final bool isLoading;
  final String? errorMessage;

  MarketMoversState({
    required this.gainers,
    required this.losers,
    required this.isLoading,
    this.errorMessage,
  });

  MarketMoversState copyWith({
    List<Quote>? gainers,
    List<Quote>? losers,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MarketMoversState(
      gainers: gainers ?? this.gainers,
      losers: losers ?? this.losers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class MarketMoversNotifier extends StateNotifier<MarketMoversState> {
  final MarketDataService _service;
  Timer? _timer;

  MarketMoversNotifier(this._service)
      : super(MarketMoversState(gainers: [], losers: [], isLoading: true)) {
    fetchMovers();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) => fetchMovers());
  }

  Future<void> fetchMovers() async {
    // Only show loading if we don't have data already
    if (state.gainers.isEmpty && state.losers.isEmpty) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(clearError: true);
    }

    try {
      final allSymbols = await _service.getAllEquitySymbols();

      if (allSymbols.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'No symbols found in NSE data.',
        );
        return;
      }

      // To keep it performant, we might want to fetch a subset or be careful.
      // Fetching ~6000 stocks in chunks of 50 = 120 requests.
      // This is okay for a background refresh every 5 mins.
      final quotes = await _service.fetchQuotesBatch(allSymbols);

      if (quotes.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'No data received from market. Please try again.',
        );
        return;
      }

      final sorted = List<Quote>.from(quotes)
        ..sort((a, b) => b.percentChange.compareTo(a.percentChange));

      // filter out stocks with 0 or null change (not traded today)
      final tradedToday =
          sorted.where((q) => q.currentPrice > 0 && q.previousClose > 0);

      final gainers =
          tradedToday.where((q) => q.percentChange > 0).take(20).toList();

      final losers = tradedToday
          .toList()
          .reversed
          .where((q) => q.percentChange < 0)
          .take(20)
          .toList();

      state = state.copyWith(
        gainers: gainers,
        losers: losers,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      print('Error in fetchMovers: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to fetch market data. Check your connection.',
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final marketMoversProvider =
    StateNotifierProvider<MarketMoversNotifier, MarketMoversState>((ref) {
  return MarketMoversNotifier(ref.watch(marketDataServiceProvider));
});
