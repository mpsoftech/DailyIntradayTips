import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/stock_item.dart';
import '../market_movers/stock_detail_screen.dart';
import '../watchlist/watchlist_provider.dart';
import 'search_provider.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final watchlistSymbols =
        ref.watch(watchlistProvider.select((s) => s.symbols));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          cursorColor: AppColors.neonPurple,
          decoration: InputDecoration(
            hintText: 'Search stocks...',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            ref.read(searchProvider.notifier).search(value);
          },
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                _searchController.clear();
                ref.read(searchProvider.notifier).showHistory();
                setState(() {});
              },
            ),
        ],
      ),
      body: searchState.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.neonPurple))
          : _buildResultsList(searchState, watchlistSymbols),
    );
  }

  Widget _buildResultsList(SearchState state, List<String> watchlistSymbols) {
    if (state.filteredStocks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: 64, color: Colors.white.withValues(alpha: 0.1)),
            const SizedBox(height: 16),
            Text(
              state.query.isEmpty ? 'Recent Searches' : 'No results found',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.filteredStocks.length,
      itemBuilder: (context, index) {
        final stock = state.filteredStocks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              _buildStockCard(stock, watchlistSymbols.contains(stock.symbol)),
        );
      },
    );
  }

  Widget _buildStockCard(StockItem stock, bool isWatchlisted) {
    final bool hasQuote = stock.quote != null;
    final bool isUp = (stock.quote?.percentChange ?? 0) >= 0;
    final color = isUp ? AppColors.neonGreen : AppColors.neonRed;

    return GestureDetector(
      onTap: () {
        ref.read(searchProvider.notifier).saveToHistory(stock);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StockDetailScreen(
              symbol: stock.symbol,
              price: stock.quote?.currentPrice.toStringAsFixed(2) ?? '0.00',
              change: (isUp ? '+' : '') +
                  (stock.quote?.percentChange.toStringAsFixed(2) ?? '0.00') +
                  '%',
              quote: stock.quote,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E2430), // Dark card color matching screenshot
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            // Left Side: Symbol and Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stock.name,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Middle: Price and Change
            if (hasQuote)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹${stock.quote!.currentPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildBadge(stock),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isUp ? '+' : ''}${stock.quote!.percentChange.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            else if (stock.isTip || stock.isOption || stock.isHistory)
              _buildBadge(stock),

            const SizedBox(width: 16),

            // Right Side: Add Icon
            GestureDetector(
              onTap: () {
                ref.read(searchProvider.notifier).toggleWatchlist(stock.symbol);
              },
              child: Icon(
                isWatchlisted ? Icons.check : Icons.add,
                color: isWatchlisted
                    ? AppColors.neonGold
                    : Colors.white.withValues(alpha: 0.5),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(StockItem stock) {
    String text = '';
    Color color = Colors.transparent;

    if (stock.isTip) {
      text = 'TIP';
      color = AppColors.neonPurple;
    } else if (stock.isOption) {
      text = 'OPTION';
      color = AppColors.neonBlue;
    } else if (stock.isHistory) {
      text = 'RECENT';
      color = AppColors.textMuted;
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const SearchScreen(),
    ),
  );
}
