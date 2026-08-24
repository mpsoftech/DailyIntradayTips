import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/stock_item.dart';
import '../market_movers/stock_detail_screen.dart';
import 'watchlist_provider.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlistState = ref.watch(watchlistProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Watchlist',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              // Manual refresh if needed, though provider has auto-refresh
              ref.invalidate(watchlistProvider);
            },
          ),
        ],
      ),
      body: watchlistState.isLoading && watchlistState.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _buildWatchlist(context, ref, watchlistState),
    );
  }

  Widget _buildWatchlist(
      BuildContext context, WidgetRef ref, WatchlistState state) {
    if (state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star_outline,
                size: 64, color: Colors.white.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text(
              'Your watchlist is empty',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add stocks from search to track them here',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.items.length,
      separatorBuilder: (context, index) =>
          const Divider(color: Colors.white10),
      itemBuilder: (context, index) {
        final stock = state.items[index];
        return _buildWatchlistItem(context, ref, stock);
      },
    );
  }

  Widget _buildWatchlistItem(
      BuildContext context, WidgetRef ref, StockItem stock) {
    final bool isUp = (stock.quote?.percentChange ?? 0) >= 0;
    final color = isUp ? AppColors.neonGreen : AppColors.neonRed;

    return ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StockDetailScreen(
              symbol: stock.symbol,
              price: stock.quote?.currentPrice.toStringAsFixed(2) ?? '0.00',
              change: (isUp ? '+' : '') +
                  (stock.quote?.percentChange.toStringAsFixed(2) ?? '0.00') +
                  '%',
            ),
          ),
        );
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      title: Text(
        stock.symbol,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        stock.name,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${stock.quote?.currentPrice.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Text(
                '${isUp ? '+' : ''}${stock.quote?.percentChange.toStringAsFixed(2) ?? '0.00'}%',
                style: TextStyle(color: color, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, color: AppColors.red),
            onPressed: () {
              ref
                  .read(watchlistProvider.notifier)
                  .toggleWatchlist(stock.symbol);
            },
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const WatchlistScreen(),
    ),
  );
}
