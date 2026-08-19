import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/models/stock_item.dart';
import '../../core/models/tip.dart';
import '../../core/network/market_data_service.dart';
import '../home/home_provider.dart';
import '../watchlist/watchlist_provider.dart';

class SearchState {
  final List<StockItem> allStocks;
  final List<StockItem> tipStocks;
  final List<StockItem> filteredStocks;
  final bool isLoading;
  final String query;

  SearchState({
    required this.allStocks,
    required this.tipStocks,
    required this.filteredStocks,
    this.isLoading = false,
    this.query = '',
  });

  SearchState copyWith({
    List<StockItem>? allStocks,
    List<StockItem>? tipStocks,
    List<StockItem>? filteredStocks,
    bool? isLoading,
    String? query,
  }) {
    return SearchState(
      allStocks: allStocks ?? this.allStocks,
      tipStocks: tipStocks ?? this.tipStocks,
      filteredStocks: filteredStocks ?? this.filteredStocks,
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final MarketDataService _marketDataService;
  final Ref _ref;
  Timer? _debounce;

  SearchNotifier(this._marketDataService, this._ref)
      : super(SearchState(
          allStocks: [],
          tipStocks: [],
          filteredStocks: [],
        )) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    await _loadStocksFromAssets();
    _observeTips();
    showHistory();
    state = state.copyWith(isLoading: false);
  }

  void _observeTips() {
    final homeState = _ref.read(homeProvider);
    final tips = homeState.tips;
    _updateTipStocks(tips);

    _ref.listen(homeProvider, (previous, next) {
      if (previous?.tips != next.tips) {
        _updateTipStocks(next.tips);
        if (state.query.isEmpty) {
          showHistory();
        } else {
          search(state.query);
        }
      }
    });
  }

  void _updateTipStocks(List<Tip> tips) {
    final tipStocks = tips.where((tip) => tip.company.isNotEmpty).map((tip) {
      final isOption = tip.company.contains('CE') || tip.company.contains('PE');
      return StockItem(
        token: '',
        symbol: tip.company,
        name: tip.company,
        isOption: isOption,
        isTip: true,
      );
    }).toList();
    state = state.copyWith(tipStocks: tipStocks);
  }

  Future<void> _loadStocksFromAssets() async {
    try {
      // Mirroring Kotlin: val file = Utils.getFileFromAssets(context, "nse_symbol.csv")
      final data = await rootBundle.loadString('assets/data/nse_symbol.csv');
      final lines = data.split('\n');
      final stocks = <StockItem>[];

      for (var line in lines) {
        final tokens = line.split(',');
        // Mirroring Kotlin: tokens.size >= 3 && tokens[0] != "Token"
        if (tokens.length >= 3 && tokens[0].trim() != 'Token') {
          stocks.add(StockItem(
            token: tokens[0].trim(),
            symbol: tokens[1].trim(),
            name: tokens[2].trim(),
          ));
        }
      }
      state = state.copyWith(allStocks: stocks);
    } catch (e) {
      debugPrint('Error loading CSV: $e');
    }
  }

  Future<void> toggleWatchlist(String symbol) async {
    await _ref.read(watchlistProvider.notifier).toggleWatchlist(symbol);
  }

  Future<void> saveToHistory(StockItem stock) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('search_history') ?? '[]';
    final List<dynamic> historyData = json.decode(historyJson);
    final history = historyData.map((e) => StockItem.fromJson(e)).toList();

    history.removeWhere((item) => item.symbol == stock.symbol);
    history.insert(0, stock.copyWith(isHistory: true));
    if (history.length > 10) history.removeLast();

    await prefs.setString(
        'search_history', json.encode(history.map((e) => e.toJson()).toList()));
  }

  Future<void> showHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('search_history') ?? '[]';
    final List<dynamic> historyData = json.decode(historyJson);
    final history = historyData.map((e) => StockItem.fromJson(e)).toList();

    List<StockItem> historyWithQuotes = [];
    for (var stock in history) {
      final quote = await _marketDataService.fetchQuote(stock.symbol);
      historyWithQuotes.add(stock.copyWith(quote: quote));
    }

    state = state.copyWith(filteredStocks: historyWithQuotes, query: '');
  }

  void search(String query) {
    state = state.copyWith(query: query);
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        showHistory();
        return;
      }
      _performFilter(query);
    });
  }

  Future<void> _performFilter(String query) async {
    final lowerQuery = query.toLowerCase();

    final startsWithMatches = <StockItem>[];
    final containsMatches = <StockItem>[];

    // 1. Check Tips (Priority)
    for (var stock in state.tipStocks) {
      if (stock.symbol.toLowerCase().startsWith(lowerQuery)) {
        startsWithMatches.add(stock);
      } else if (stock.symbol.toLowerCase().contains(lowerQuery)) {
        containsMatches.add(stock);
      }
    }

    // 2. Check All Stocks from CSV
    for (var stock in state.allStocks) {
      if (stock.symbol.toLowerCase().startsWith(lowerQuery)) {
        startsWithMatches.add(stock);
      } else if (stock.symbol.toLowerCase().contains(lowerQuery) ||
          stock.name.toLowerCase().contains(lowerQuery)) {
        containsMatches.add(stock);
      }
    }

    // Combine local results
    final uniqueResults = <String, StockItem>{};
    for (var stock in [...startsWithMatches, ...containsMatches]) {
      if (!uniqueResults.containsKey(stock.symbol)) {
        uniqueResults[stock.symbol] = stock;
      }
      if (uniqueResults.length >= 50) break;
    }

    // 3. Fallback to API Search if local results are insufficient
    if (uniqueResults.length < 10) {
      final apiResults = await _marketDataService.searchSymbols(query);
      for (var stock in apiResults) {
        if (!uniqueResults.containsKey(stock.symbol)) {
          uniqueResults[stock.symbol] = stock;
        }
      }
    }

    final results = uniqueResults.values.toList();
    state = state.copyWith(filteredStocks: results);

    // 4. Fetch live quotes for top results
    _fetchQuotesForResults(results.take(5).toList());
  }

  Future<void> _fetchQuotesForResults(List<StockItem> items) async {
    final updatedResults = List<StockItem>.from(state.filteredStocks);

    for (var item in items) {
      final quote = await _marketDataService.fetchQuote(item.symbol);
      if (quote != null) {
        final index = updatedResults.indexWhere((e) => e.symbol == item.symbol);
        if (index != -1) {
          updatedResults[index] = updatedResults[index].copyWith(quote: quote);
          state = state.copyWith(filteredStocks: List.from(updatedResults));
        }
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }
}

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final marketDataService = ref.watch(marketDataServiceProvider);
  return SearchNotifier(marketDataService, ref);
});
