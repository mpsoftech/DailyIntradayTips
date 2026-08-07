import 'package:dit_flutter/features/home/home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/market_data_service.dart';

class ViewedTipsNotifier extends StateNotifier<Set<String>> {
  final MarketDataService _service;
  ViewedTipsNotifier(this._service) : super({});

  void markAsViewed(String symbol) {
    if (state.contains(symbol)) return;

    state = {...state, symbol};
    _service.incrementTipViews(symbol);
  }
}

final viewedTipsProvider =
    StateNotifierProvider<ViewedTipsNotifier, Set<String>>((ref) {
  final service = ref.watch(marketDataServiceProvider);
  return ViewedTipsNotifier(service);
});
