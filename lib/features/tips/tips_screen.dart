import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Long Term',
    'Short Term',
    'Intraday',
    'Special'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Text(
                'Stock Market Tips',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'MontserratSemiBold',
                ),
              ),
            ),

            // Categories
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.neonPurple
                            : AppColors.bgDarkCard,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.neonPurple
                              : Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Membership Banner
                  _buildMembershipBanner(),
                  const SizedBox(height: 24),

                  // Tip Card
                  _buildTipCard(
                    symbol: 'HCC',
                    entry: '₹20',
                    target: '₹23',
                    sl: '₹18',
                    roi: '+10.30%',
                    timestamp: '11:35 AM - 19/Jul/2026',
                  ),

                  const SizedBox(height: 24),

                  // Ad Placeholder
                  _buildAdPlaceholder(),

                  const SizedBox(height: 24),

                  // Second Tip Card
                  _buildTipCard(
                    symbol: 'test',
                    entry: '₹100',
                    target: '₹120',
                    sl: '₹90',
                    roi: '+20.00%',
                    timestamp: '12:00 PM - 19/Jul/2026',
                  ),

                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFEAB308)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium,
              color: Color(0xFF6B4200), size: 24),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Become Gold Member',
              style: TextStyle(
                color: Color(0xFF6B4200),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const Text(
            'View Benefits >',
            style: TextStyle(
              color: Color(0xFF6B4200),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard({
    required String symbol,
    required String entry,
    required String target,
    required String sl,
    required String roi,
    required String timestamp,
  }) {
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
            children: [
              Text(
                symbol,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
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
              _buildPickDetail('Entry', entry),
              _buildPickDetail('Target', target, showCheck: true),
              _buildPickDetail('SL', sl),
              _buildPickDetail('ROI', roi, valueColor: Colors.green),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.visibility_outlined,
                  color: AppColors.textSecondary, size: 16),
              const SizedBox(width: 6),
              const Text('1.2K',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const Spacer(),
              Text(timestamp,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPickDetail(String label, String value,
      {Color valueColor = Colors.white, bool showCheck = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(value,
                style: TextStyle(
                    color: valueColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            if (showCheck) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check, color: Colors.green, size: 16),
            ]
          ],
        ),
      ],
    );
  }

  Widget _buildAdPlaceholder() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(Icons.info_outline, color: Colors.blue, size: 14),
              const Icon(Icons.more_vert, color: Colors.blue, size: 14),
            ],
          ),
          Image.network(
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR6A5N_H-4-J6bK-vjZ_Vp0hB-v_9uL4p9uLw&s', // Placeholder for the Elliott Wave image
            height: 180,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 180,
              color: Colors.white,
              child: const Center(
                  child: Text('Ad Content',
                      style: TextStyle(color: Colors.black))),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(
                  'Elliott Wave Strategy',
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                Text(
                  'Trade Using Advanced Elliott Wave',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('REGISTER NOW',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ),
          const Divider(height: 1, color: Colors.grey),
          const Padding(
            padding: EdgeInsets.all(4.0),
            child: Text(
              'SEBI "Research Analyst" No: INH000001097 / BSE enlistment No. 5069...',
              style: TextStyle(color: Colors.black, fontSize: 7),
              textAlign: TextAlign.center,
            ),
          ),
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
