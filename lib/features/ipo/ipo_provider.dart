import 'package:flutter_riverpod/legacy.dart';
import '../../core/models/ipo_item.dart';
import '../../core/network/market_data_service.dart';
import '../home/home_provider.dart';

class IpoState {
  final List<IpoItem> openIpos;
  final List<IpoItem> upcomingIpos;
  final List<IpoItem> closedIpos;
  final List<IpoItem> goodIpos;
  final bool isLoading;

  IpoState({
    this.openIpos = const [],
    this.upcomingIpos = const [],
    this.closedIpos = const [],
    this.goodIpos = const [],
    this.isLoading = false,
  });

  IpoState copyWith({
    List<IpoItem>? openIpos,
    List<IpoItem>? upcomingIpos,
    List<IpoItem>? closedIpos,
    List<IpoItem>? goodIpos,
    bool? isLoading,
  }) {
    return IpoState(
      openIpos: openIpos ?? this.openIpos,
      upcomingIpos: upcomingIpos ?? this.upcomingIpos,
      closedIpos: closedIpos ?? this.closedIpos,
      goodIpos: goodIpos ?? this.goodIpos,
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
      final results = await Future.wait([
        _service.fetchIpos('open'),
        _service.fetchIpos('upcoming'),
        _service.fetchIpos('closed'),
        _service.fetchGoodIposFromFirestore(),
      ]);

      final open = results[0] as List<IpoItem>;
      final upcoming = results[1] as List<IpoItem>;
      final closed = results[2] as List<IpoItem>;
      final good = results[3] as List<IpoItem>;

      // Sort good IPOs by premium percentage (if available) or name
      good.sort((a, b) =>
          (b.premiumPercentage ?? 0.0).compareTo(a.premiumPercentage ?? 0.0));

      state = state.copyWith(
        openIpos: open,
        upcomingIpos: upcoming,
        closedIpos: closed,
        goodIpos: good,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final ipoProvider = StateNotifierProvider<IpoNotifier, IpoState>((ref) {
  return IpoNotifier(ref.watch(marketDataServiceProvider));
});
