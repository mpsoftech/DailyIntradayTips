import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_client.dart';
import '../../core/models/stock_item.dart';
import '../../core/network/market_data_service.dart';
import '../../core/router/auth_state.dart';
import '../home/home_provider.dart';

class WatchlistState {
  final List<StockItem> items;
  final List<String> symbols; // Keep track of symbols for quick lookup
  final bool isLoading;

  WatchlistState({
    required this.items,
    required this.symbols,
    this.isLoading = false,
  });

  WatchlistState copyWith({
    List<StockItem>? items,
    List<String>? symbols,
    bool? isLoading,
  }) {
    return WatchlistState(
      items: items ?? this.items,
      symbols: symbols ?? this.symbols,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WatchlistNotifier extends StateNotifier<WatchlistState> {
  final MarketDataService _marketDataService;
  final Ref _ref;
  StreamSubscription? _firestoreSubscription;
  Timer? _refreshTimer;

  WatchlistNotifier(this._marketDataService, this._ref)
      : super(WatchlistState(items: [], symbols: [])) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    await _loadLocalWatchlist();
    _setupFirestoreListener();
    _startAutoRefresh();
    state = state.copyWith(isLoading: false);
  }

  void _setupFirestoreListener() {
    _firestoreSubscription?.cancel();

    // Listen to auth changes to re-setup firestore listener
    _ref.listen(authControllerProvider, (previous, next) {
      if (previous?.uid != next.uid) {
        _setupFirestoreListener();
      }
    });

    final auth = _ref.read(authControllerProvider);
    if (auth.isLoggedIn && auth.uid != null) {
      _firestoreSubscription = ApiClient.instance
          .collection('Users')
          .doc(auth.uid)
          .collection('Watchlist')
          .snapshots()
          .listen((snapshot) {
        final symbols = snapshot.docs.map((doc) => doc.id).toList();
        _updateItemsFromSymbols(symbols);
      });
    }
  }

  Future<void> _loadLocalWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final symbols = prefs.getStringList('watchlist_json') ?? [];
    await _updateItemsFromSymbols(symbols);
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _refreshQuotes();
    });
  }

  Future<void> _refreshQuotes() async {
    if (state.symbols.isEmpty) return;
    await _updateItemsFromSymbols(state.symbols);
  }

  Future<void> _updateItemsFromSymbols(List<String> symbols) async {
    List<StockItem> newItems = [];
    for (var symbol in symbols) {
      final quote = await _marketDataService.fetchQuote(symbol);
      newItems.add(StockItem(
        token: '',
        symbol: symbol,
        name: symbol,
        quote: quote,
      ));
    }
    state = state.copyWith(items: newItems, symbols: symbols);

    // Sync back to local storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('watchlist_json', symbols);
  }

  Future<void> toggleWatchlist(String symbol) async {
    final auth = _ref.read(authControllerProvider);
    final currentSymbols = List<String>.from(state.symbols);

    if (currentSymbols.contains(symbol)) {
      currentSymbols.remove(symbol);
      if (auth.isLoggedIn && auth.uid != null) {
        await ApiClient.instance
            .collection('Users')
            .doc(auth.uid)
            .collection('Watchlist')
            .doc(symbol)
            .delete();
      }
    } else {
      currentSymbols.add(symbol);
      if (auth.isLoggedIn && auth.uid != null) {
        await ApiClient.instance
            .collection('Users')
            .doc(auth.uid)
            .collection('Watchlist')
            .doc(symbol)
            .set({
          'symbol': symbol,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    await _updateItemsFromSymbols(currentSymbols);
  }

  @override
  void dispose() {
    _firestoreSubscription?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }
}

final watchlistProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  final marketDataService = ref.watch(marketDataServiceProvider);
  return WatchlistNotifier(marketDataService, ref);
});
