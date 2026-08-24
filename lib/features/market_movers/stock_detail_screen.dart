import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/quote.dart';
import '../../core/theme/app_colors.dart';
import '../watchlist/watchlist_provider.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';
import '../../core/preview/mock_data.dart';

class StockDetailScreen extends ConsumerWidget {
  final String symbol;
  final String price;
  final String change;
  final Quote? quote;

  const StockDetailScreen({
    super.key,
    required this.symbol,
    required this.price,
    required this.change,
    this.quote,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isUp = !change.contains('-');
    final watchlist = ref.watch(watchlistProvider);
    final isInWatchlist = watchlist.symbols.contains(symbol);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              symbol,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '₹$price $change',
              style: TextStyle(
                color: isUp ? Colors.green : AppColors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isInWatchlist ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isInWatchlist ? AppColors.neonGold : Colors.white,
            ),
            onPressed: () {
              ref.read(watchlistProvider.notifier).toggleWatchlist(symbol);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // OHLC Card
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Market Summary',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    children: [
                      _buildDetailItem('Open',
                          '₹${quote?.openPrice.toStringAsFixed(2) ?? '0.00'}'),
                      _buildDetailItem('Prev Close',
                          '₹${quote?.previousClose.toStringAsFixed(2) ?? '0.00'}'),
                      _buildDetailItem('High',
                          '₹${quote?.highPrice.toStringAsFixed(2) ?? '0.00'}',
                          color: Colors.green),
                      _buildDetailItem('Low',
                          '₹${quote?.lowPrice.toStringAsFixed(2) ?? '0.00'}',
                          color: AppColors.red),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Performance Card
            const Text(
              'Market Depth',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Volume',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      Text('${_formatLargeNumber(quote?.volume ?? 0)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('52-Week Range',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  _buildRangeIndicator(context),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Analysis Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1420),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.pinkAccent.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.analytics_outlined,
                          color: Colors.pinkAccent, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Trader\'s Note',
                        style: TextStyle(
                          color: Colors.pinkAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isUp
                        ? '$symbol is showing strong bullish momentum today with a ${quote?.percentChange.toStringAsFixed(2)}% gain. The volume profile suggests active participation.'
                        : '$symbol is under selling pressure today, down by ${quote?.percentChange.abs().toStringAsFixed(2)}%. Monitor the support levels near ₹${quote?.lowPrice.toStringAsFixed(2)}.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: child,
    );
  }

  Widget _buildDetailItem(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
              color: color ?? Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }

  Widget _buildRangeIndicator(BuildContext context) {
    final range = quote?.fiftyTwoWeekRange.split('-') ?? [];
    if (range.length < 2) {
      return const Text('Range data unavailable',
          style: TextStyle(color: Colors.white24, fontSize: 12));
    }

    final low = double.tryParse(range[0].replaceAll(',', '').trim()) ?? 0.0;
    final high = double.tryParse(range[1].replaceAll(',', '').trim()) ?? 0.0;
    final current = quote?.currentPrice ?? 0.0;

    double progress = 0.0;
    if (high > low) {
      progress = (current - low) / (high - low);
      progress = progress.clamp(0.0, 1.0);
    }

    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.neonPurple, AppColors.neonBlue],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('₹${low.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 11)),
            Text('₹${high.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ],
    );
  }

  String _formatLargeNumber(double val) {
    if (val >= 10000000) return '${(val / 10000000).toStringAsFixed(2)} Cr';
    if (val >= 100000) return '${(val / 100000).toStringAsFixed(2)} L';
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(1)} K';
    return val.toStringAsFixed(0);
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: StockDetailScreen(
        symbol: 'RELIANCE',
        price: '2550.00',
        change: '+2.00%',
        quote: MockData.quote,
      ),
    ),
  );
}
