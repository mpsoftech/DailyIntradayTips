import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../core/models/quote.dart';
import '../../core/models/tip.dart';
import '../../core/network/market_data_service.dart';

class HomeState {
  final Quote nifty;
  final Quote bankNifty;
  final Quote sensex;
  final List<Tip> tips;
  final bool isMarketOpen;
  final bool isLoading;
  final Map<String, Quote> quotes; // Map of symbol -> Quote

  HomeState({
    required this.nifty,
    required this.bankNifty,
    required this.sensex,
    required this.tips,
    required this.isMarketOpen,
    required this.isLoading,
    required this.quotes,
  });

  Quote? get topPickQuote =>
      tips.isNotEmpty ? quotes[tips.first.company] : null;

  HomeState copyWith({
    Quote? nifty,
    Quote? bankNifty,
    Quote? sensex,
    List<Tip>? tips,
    bool? isMarketOpen,
    bool? isLoading,
    Map<String, Quote>? quotes,
  }) {
    return HomeState(
      nifty: nifty ?? this.nifty,
      bankNifty: bankNifty ?? this.bankNifty,
      sensex: sensex ?? this.sensex,
      tips: tips ?? this.tips,
      isMarketOpen: isMarketOpen ?? this.isMarketOpen,
      isLoading: isLoading ?? this.isLoading,
      quotes: quotes ?? this.quotes,
    );
  }

  double get averageChange =>
      (nifty.percentChange + bankNifty.percentChange + sensex.percentChange) /
      3.0;
}

class HomeNotifier extends StateNotifier<HomeState> {
  final MarketDataService _service;
  Timer? _timer;
  StreamSubscription? _tipsSubscription;

  HomeNotifier(this._service)
      : super(HomeState(
          nifty: Quote.empty('^NSEI'),
          bankNifty: Quote.empty('^NSEBANK'),
          sensex: Quote.empty('^BSESN'),
          tips: [],
          isMarketOpen: false,
          isLoading: true,
          quotes: {},
        )) {
    fetchInitialData();
    startPolling();
    _listenToTips();
  }

  void _listenToTips() {
    _tipsSubscription?.cancel();
    _tipsSubscription = _service.getTipsStream().listen((tips) {
      if (tips.isEmpty) return;
      // Ensure tips are sorted: Active first, then by recency (updatedAt DESC)
      final sortedTips = List<Tip>.from(tips)
        ..sort((a, b) {
          // 1. Target Done at bottom
          if (a.targetDone != b.targetDone) {
            return a.targetDone ? 1 : -1;
          }
          // 2. Latest at top
          final timeSort = b.updatedAt.compareTo(a.updatedAt);
          if (timeSort != 0) return timeSort;
          // 3. Alphabetical fallback
          return a.company.compareTo(b.company);
        });
      state = state.copyWith(tips: sortedTips);
      _updateAllVisibleQuotes();
    });
  }

  Future<void> fetchInitialData() async {
    state = state.copyWith(isLoading: true);
    try {
      final tips = await _service.fetchTips();
      // Ensure tips are sorted: Active first, then by recency (updatedAt DESC)
      final sortedTips = List<Tip>.from(tips)
        ..sort((a, b) {
          if (a.targetDone != b.targetDone) {
            return a.targetDone ? 1 : -1;
          }
          final timeSort = b.updatedAt.compareTo(a.updatedAt);
          if (timeSort != 0) return timeSort;
          return a.company.compareTo(b.company);
        });
      state = state.copyWith(
          tips: sortedTips,
          isMarketOpen: _service.isMarketOpen(),
          isLoading: false);
      _updateIndices();
      _updateAllVisibleQuotes();
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateIndices();
      state = state.copyWith(isMarketOpen: _service.isMarketOpen());
      _updateAllVisibleQuotes();
    });
  }

  Future<void> _updateIndices() async {
    final n = await _service.fetchQuote('^NSEI');
    final bn = await _service.fetchQuote('^NSEBANK');
    final s = await _service.fetchQuote('^BSESN');

    state = state.copyWith(
      nifty: n ?? state.nifty,
      bankNifty: bn ?? state.bankNifty,
      sensex: s ?? state.sensex,
    );
  }

  Future<void> _updateAllVisibleQuotes() async {
    final updatedQuotes = Map<String, Quote>.from(state.quotes);

    // Fetch quotes for all tips
    final symbolsToFetch = state.tips.map((e) => e.company).toList();

    for (final symbol in symbolsToFetch) {
      final quote = await _service.fetchQuote(symbol);
      if (quote != null) {
        updatedQuotes[symbol] = quote;
      }
    }

    state = state.copyWith(quotes: updatedQuotes);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tipsSubscription?.cancel();
    super.dispose();
  }
}

final marketDataServiceProvider = Provider((ref) => MarketDataService());

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref.watch(marketDataServiceProvider));
});
