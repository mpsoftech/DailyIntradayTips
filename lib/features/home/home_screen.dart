import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildMarketSentimentCard(),
                  const SizedBox(height: 20),
                  _buildIndicesRow(),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Today\'s Top Picks',
                      icon: Icons.local_fire_department_rounded,
                      iconColor: Colors.orange),
                  const SizedBox(height: 12),
                  _buildTopPickCard(),
                  const SizedBox(height: 24),
                  _buildSectionHeader('My Watchlist',
                      icon: Icons.star_rounded,
                      iconColor: Colors.amber,
                      trailingText: 'Add stocks to track'),
                  const SizedBox(height: 12),
                  _buildWatchlistGrid(),
                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),

            // Notification FAB
            Positioned(
              bottom: 100,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.bgDark,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neonGold, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonGold.withOpacity(0.2),
                        blurRadius: 10,
                      )
                    ]),
                child: const Icon(Icons.notifications_none_rounded,
                    color: AppColors.neonGold, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.neonPurple, width: 2),
            gradient: const LinearGradient(
              colors: [AppColors.neonPurple, Colors.deepPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          alignment: Alignment.center,
          child: const Text(
            'G',
            style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning 👋',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              Text(
                'Guest User',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        _buildHeaderIcon(Icons.search),
        const SizedBox(width: 12),
        _buildHeaderIcon(Icons.workspace_premium,
            iconColor: AppColors.neonGold),
        const SizedBox(width: 12),
        const Text(
          'Market Closed',
          style: TextStyle(
              color: AppColors.red, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildHeaderIcon(IconData icon, {Color iconColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: iconColor, size: 22),
    );
  }

  Widget _buildMarketSentimentCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.withOpacity(0.2), Colors.black.withOpacity(0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Market is Bearish\nToday',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  'Be cautious with your trades.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6), fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.white24, size: 40),
          const SizedBox(width: 12),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.red.withOpacity(0.5), width: 4),
            ),
            alignment: Alignment.center,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('97',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                Text('Bearish\nScore',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 8)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildIndicesRow() {
    return Row(
      children: [
        Expanded(
            child:
                _buildIndexCard('NIFTY 50', '₹23,996.25', '-191.45 (-0.79%)')),
        const SizedBox(width: 12),
        Expanded(
            child: _buildIndexCard(
                'BANK NIFTY', '₹57,126.80', '-708.55 (-1.23%)')),
      ],
    );
  }

  Widget _buildIndexCard(String title, String value, String change) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.chevron_right, color: Colors.red, size: 14),
              Text(change,
                  style: const TextStyle(color: Colors.red, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title,
      {required IconData icon,
      required Color iconColor,
      String? trailingText}) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        const Spacer(),
        if (trailingText != null)
          Text(trailingText,
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12))
        else
          const Text('View All',
              style: TextStyle(
                  color: AppColors.neonGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildTopPickCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium,
                  color: AppColors.neonGold, size: 16),
              const SizedBox(width: 4),
              const Text('Premium Pick',
                  style: TextStyle(color: AppColors.neonGold, fontSize: 12)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.2)),
                ),
                child: const Row(
                  children: [
                    Text('High Confidence',
                        style: TextStyle(color: Colors.green, fontSize: 10)),
                    SizedBox(width: 4),
                    Icon(Icons.check_circle_outline,
                        color: Colors.green, size: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text('HCC',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('BUY',
                    style: TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              // Placeholder for Sparkline
              SizedBox(
                width: 80,
                height: 40,
                child: CustomPaint(painter: _SparklinePainter()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPickDetail('Entry', '₹20'),
              _buildPickDetail('Target', '₹23'),
              _buildPickDetail('SL', '₹18'),
              _buildPickDetail('ROI', '+10.30%', valueColor: Colors.green),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white10),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.visibility_outlined,
                  color: AppColors.textSecondary, size: 16),
              SizedBox(width: 6),
              Text('1.2K',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPickDetail(String label, String value,
      {Color valueColor = Colors.white}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: valueColor, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildWatchlistGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        _buildGridItem('Watchlist', Icons.add, AppColors.neonPurple),
        _buildGridItem('IPO', Icons.trending_up, AppColors.neonRed),
        _buildGridItem('Special Tips', Icons.stars, AppColors.neonGold),
        _buildGridItem('Rewards', Icons.card_giftcard, AppColors.neonGold),
        _buildGridItem('Gainers', Icons.arrow_upward, Colors.green),
        _buildGridItem('Losers', Icons.arrow_downward, AppColors.red),
      ],
    );
  }

  Widget _buildGridItem(String title, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.lineTo(size.width * 0.2, size.height * 0.6);
    path.lineTo(size.width * 0.4, size.height * 0.9);
    path.lineTo(size.width * 0.6, size.height * 0.4);
    path.lineTo(size.width * 0.8, size.height * 0.5);
    path.lineTo(size.width, size.height * 0.2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
