import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/ipo_item.dart';
import '../../core/network/market_data_service.dart';
import '../home/home_provider.dart';

class IpoState {
  final List<IpoItem> openIpos;
  final List<IpoItem> upcomingIpos;
  final List<IpoItem> closedIpos;
  final bool isLoading;

  IpoState({
    this.openIpos = const [],
    this.upcomingIpos = const [],
    this.closedIpos = const [],
    this.isLoading = false,
  });

  IpoState copyWith({
    List<IpoItem>? openIpos,
    List<IpoItem>? upcomingIpos,
    List<IpoItem>? closedIpos,
    bool? isLoading,
  }) {
    return IpoState(
      openIpos: openIpos ?? this.openIpos,
      upcomingIpos: upcomingIpos ?? this.upcomingIpos,
      closedIpos: closedIpos ?? this.closedIpos,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class IpoNotifier extends StateNotifier<IpoState> {
  final MarketDataService _service;

  IpoNotifier(this._service) : super(IpoState()) {
    fetchIpos();
  }

  Future<void> fetchIpos() async {
    state = state.copyWith(isLoading: true);
    try {
      final List<List<IpoItem>> results = await Future.wait<List<IpoItem>>([
        _service.fetchIpos('open'),
        _service.fetchIpos('upcoming'),
        _service.fetchIpos('closed'),
      ]);

      state = state.copyWith(
        openIpos: results[0],
        upcomingIpos: results[1],
        closedIpos: results[2],
        isLoading: false,
      );
    } catch (e) {
      print('IpoNotifier Error: $e');
      state = state.copyWith(isLoading: false);
    }
  }
}

final ipoProvider = StateNotifierProvider<IpoNotifier, IpoState>((ref) {
  return IpoNotifier(ref.watch(marketDataServiceProvider));
});
