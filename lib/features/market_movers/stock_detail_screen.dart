import 'package:flutter/material.dart';
import '../../core/models/quote.dart';
import '../../core/theme/app_colors.dart';

class StockDetailScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final bool isUp = !change.contains('-');

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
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
                color: isUp ? Colors.green : Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {},
          ),
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: const BoxDecoration(
              color: AppColors.neonPurple,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon:
                  const Icon(Icons.trending_up, color: Colors.white, size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // OHLC Card
            _buildInfoCard(
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                children: [
                  _buildDetailItem('Open',
                      '₹${quote?.openPrice.toStringAsFixed(2) ?? '0.00'}'),
                  _buildDetailItem('Close',
                      '₹${quote?.previousClose.toStringAsFixed(2) ?? '0.00'}'),
                  _buildDetailItem('High',
                      '₹${quote?.highPrice.toStringAsFixed(2) ?? '0.00'}',
                      color: Colors.green),
                  _buildDetailItem(
                      'Low', '₹${quote?.lowPrice.toStringAsFixed(2) ?? '0.00'}',
                      color: Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Technical Indicators',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Volume Profile & Range Card
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Volume: ${quote?.volume.toStringAsFixed(0) ?? '0'}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 8),
                  Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Container(
                        height: 8,
                        width: MediaQuery.of(context).size.width * 0.5,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.neonPurple, Colors.blueAccent],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('52-Week Range',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildRangeText(
                          quote?.fiftyTwoWeekRange.split('-').first.trim() ??
                              '0.00'),
                      _buildRangeText(
                          quote?.fiftyTwoWeekRange.split('-').last.trim() ??
                              '0.00'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Buy/Sell Qty Card
            _buildInfoCard(
              child: Column(
                children: [
                  _buildQtyItem('Buy Qty', '125k', Colors.green),
                  const Divider(color: Colors.white10, height: 24),
                  _buildQtyItem('Sell Qty', '98k', Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Trader's Note Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1420), // Dark reddish/purple tint
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trader\'s Note',
                    style: TextStyle(
                      color: Colors.pinkAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Analysis for $symbol...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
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
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(24),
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

  Widget _buildRangeText(String value) {
    return Text(value,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12));
  }

  Widget _buildQtyItem(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
        Text(value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }
}
