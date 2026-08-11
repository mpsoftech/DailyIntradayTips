import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/models/news_item.dart';
import '../../core/services/news_service.dart';

class GlobalNewsState {
  final List<NewsItem> items;
  final bool isLoading;
  final String? error;

  GlobalNewsState({
    required this.items,
    required this.isLoading,
    this.error,
  });

  GlobalNewsState copyWith({
    List<NewsItem>? items,
    bool? isLoading,
    String? error,
  }) {
    return GlobalNewsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class GlobalNewsNotifier extends StateNotifier<GlobalNewsState> {
  GlobalNewsNotifier() : super(GlobalNewsState(items: [], isLoading: true)) {
    _init();
  }

  static const String _kCacheKey = 'cached_global_news';

  Future<void> _init() async {
    await _loadCache();
    await fetchNews();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_kCacheKey);
      if (cached != null) {
        final List<dynamic> decoded = json.decode(cached);
        final items = decoded.map((e) => NewsItem.fromJson(e)).toList();
        state = state.copyWith(items: items, isLoading: false);
      }
    } catch (e) {
      print('Error loading news cache: $e');
    }
  }

  Future<void> fetchNews() async {
    try {
      final freshNews = await NewsService.instance.fetchGlobalNews();
      if (freshNews.isEmpty) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final List<NewsItem> currentItems = List.from(state.items);

      // Merge avoiding duplicates by title or content
      for (var newItem in freshNews) {
        final exists = currentItems.any((item) =>
            (newItem.title != null && item.title == newItem.title) ||
            item.content == newItem.content);
        if (!exists) {
          currentItems.insert(0, newItem);
        }
      }

      // Sort by date DESC
      currentItems.sort((a, b) => b.dateTime.compareTo(a.dateTime));

      // Limit to 50
      final limited = currentItems.length > 50
          ? currentItems.take(50).toList()
          : currentItems;

      state = state.copyWith(items: limited, isLoading: false);

      // Save to cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _kCacheKey, json.encode(limited.map((e) => e.toJson()).toList()));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final globalNewsProvider =
    StateNotifierProvider<GlobalNewsNotifier, GlobalNewsState>((ref) {
  return GlobalNewsNotifier();
});
