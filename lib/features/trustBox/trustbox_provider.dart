import 'package:flutter_riverpod/legacy.dart';

import '../../core/models/trust_box_item.dart';
import '../../core/network/api_client.dart';

enum TrustBoxFilter { all, today, lastMonth, lastYear }

class TrustBoxState {
  final List<TrustBoxItem> items;
  final TrustBoxFilter filter;
  final bool isLoading;
  final String searchQuery;

  TrustBoxState({
    required this.items,
    this.filter = TrustBoxFilter.all,
    this.isLoading = true,
    this.searchQuery = '',
  });

  TrustBoxState copyWith({
    List<TrustBoxItem>? items,
    TrustBoxFilter? filter,
    bool? isLoading,
    String? searchQuery,
  }) {
    return TrustBoxState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<TrustBoxItem> get filteredItems {
    var filtered = items;

    // Search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((item) {
        return item.message.toLowerCase().contains(searchQuery.toLowerCase()) ||
            item.status.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();
    }

    // Time filter
    final now = DateTime.now();
    switch (filter) {
      case TrustBoxFilter.today:
        final startOfToday = DateTime(now.year, now.month, now.day);
        filtered = filtered
            .where((item) => item.dateTime.isAfter(startOfToday))
            .toList();
        break;
      case TrustBoxFilter.lastMonth:
        final firstDayOfLastMonth = DateTime(now.year, now.month - 1, 1);
        final lastDayOfLastMonth = DateTime(now.year, now.month, 0, 23, 59, 59);
        filtered = filtered.where((item) {
          return item.dateTime.isAfter(firstDayOfLastMonth) &&
              item.dateTime.isBefore(lastDayOfLastMonth);
        }).toList();
        break;
      case TrustBoxFilter.lastYear:
        final firstDayOfLastYear = DateTime(now.year - 1, 1, 1);
        final lastDayOfLastYear = DateTime(now.year - 1, 12, 31, 23, 59, 59);
        filtered = filtered.where((item) {
          return item.dateTime.isAfter(firstDayOfLastYear) &&
              item.dateTime.isBefore(lastDayOfLastYear);
        }).toList();
        break;
      case TrustBoxFilter.all:
        break;
    }
    return filtered;
  }

  double get totalProfit {
    double total = 0;
    for (var item in filteredItems) {
      final amountStr = item.message
          .replaceAll(',', '')
          .replaceAll('+', '')
          .replaceAll('-', '')
          .replaceAll('₹', '')
          .trim();
      final amount = double.tryParse(amountStr) ?? 0;

      if (item.status.contains('Profit') ||
          item.status.contains('Options') ||
          item.status == 'Intraday') {
        total += amount;
      } else if (item.status.contains('Loss')) {
        total -= amount;
      }
    }
    return total;
  }
}

class TrustBoxNotifier extends StateNotifier<TrustBoxState> {
  TrustBoxNotifier() : super(TrustBoxState(items: [])) {
    _listenToItems();
  }

  void _listenToItems() {
    ApiClient.instance.getTrustBoxStream().listen((data) {
      final items = data.map((e) => TrustBoxItem.fromJson(e)).toList();
      state = state.copyWith(items: items, isLoading: false);
    });
  }

  void setFilter(TrustBoxFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final trustBoxProvider =
    StateNotifierProvider<TrustBoxNotifier, TrustBoxState>((ref) {
  return TrustBoxNotifier();
});
