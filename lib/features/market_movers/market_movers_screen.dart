import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'stock_detail_screen.dart';

class MarketMoversScreen extends StatefulWidget {
  final int initialIndex;
  const MarketMoversScreen({super.key, this.initialIndex = 0});

  @override
  State<MarketMoversScreen> createState() => _MarketMoversScreenState();
}

class _MarketMoversScreenState extends State<MarketMoversScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: 2, vsync: this, initialIndex: widget.initialIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          'Top Gainers',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.neonPurple,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          tabs: const [
            Tab(text: 'Top Gainers'),
            Tab(text: 'Top Losers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMoversList(isGainers: true),
          _buildMoversList(isGainers: false),
        ],
      ),
    );
  }

  Widget _buildMoversList({required bool isGainers}) {
    // Dummy data
    final data = isGainers
        ? [
            {'symbol': 'TATACOMM', 'price': '1,800.70', 'change': '+2.23%'},
            {'symbol': 'M&M', 'price': '3,229.70', 'change': '+1.71%'},
            {'symbol': 'TCS', 'price': '2,242.90', 'change': '+1.57%'},
            {'symbol': 'HCLTECH', 'price': '1,244.70', 'change': '+0.60%'},
            {'symbol': 'KOTAKBANK', 'price': '383.35', 'change': '+0.58%'},
            {'symbol': 'SUNPHARMA', 'price': '1,954.00', 'change': '+0.57%'},
            {'symbol': 'HINDUNILVR', 'price': '2,161.80', 'change': '+0.33%'},
            {'symbol': 'ONGC', 'price': '252.37', 'change': '+0.19%'},
          ]
        : [
            {'symbol': 'RELIANCE', 'price': '2,450.00', 'change': '-1.23%'},
            {'symbol': 'INFY', 'price': '1,420.70', 'change': '-1.71%'},
            {'symbol': 'ICICIBANK', 'price': '942.90', 'change': '-1.57%'},
            {'symbol': 'AXISBANK', 'price': '1,044.70', 'change': '-0.60%'},
          ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: data.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = data[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StockDetailScreen(
                  symbol: item['symbol']!,
                  price: item['price']!,
                  change: item['change']!,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2430),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item['symbol']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${item['price']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['change']!,
                      style: TextStyle(
                        color: isGainers ? Colors.green : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
