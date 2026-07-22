import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class TrustBoxScreen extends StatefulWidget {
  const TrustBoxScreen({super.key});

  @override
  State<TrustBoxScreen> createState() => _TrustboxscreenState();
}

class _TrustboxscreenState extends State<TrustBoxScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Today', 'Last Month', 'Last Year'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildFilterChips(),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildTotalProfitCard(),
                  const SizedBox(height: 24),
                  _buildVerifiedProfitGrid(),
                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Trust Box',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: 'MontserratSemiBold',
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.neonPurple : AppColors.bgDarkCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.neonPurple
                      : Colors.white.withOpacity(0.05),
                ),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTotalProfitCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFEAB308).withOpacity(0.2),
            const Color(0xFFEAB308).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Verified Profit (All Time)',
                  style: TextStyle(
                    color: const Color(0xFFEAB308).withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '+ ₹566,641',
                  style: TextStyle(
                    color: Color(0xFFEAB308),
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Verified by 30 users',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAB308),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEAB308).withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: 2,
                )
              ],
            ),
            child:
                const Icon(Icons.shield_rounded, color: Colors.black, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedProfitGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 12, // Number of items in the image
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return _buildProfitGridItem(index);
      },
    );
  }

  Widget _buildProfitGridItem(int index) {
    // Alternating between profit and loss for demonstration (image mostly shows profits)
    final isLoss = index == 9;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Screenshot Placeholder
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bgDarkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
              image: DecorationImage(
                image: NetworkImage(
                  'https://picsum.photos/seed/${index + 42}/300/400', // Random screenshots
                ),
                fit: BoxFit.cover,
                opacity: 0.7,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Profit',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        Text(
          isLoss ? '- 200' : '+ ${2000 + (index * 123)}',
          style: TextStyle(
            color: isLoss ? AppColors.red : AppColors.neonCyan,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: isLoss ? AppColors.red : Colors.green,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              isLoss ? 'Verified Loss' : 'Verified Profit',
              style: TextStyle(
                color: isLoss ? AppColors.red : Colors.green,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '10:14 AM | 24/Jul/2026',
          style: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}
