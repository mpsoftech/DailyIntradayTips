import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/ipo_item.dart';
import 'ipo_detail_screen.dart';
import 'ipo_provider.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class IpoScreen extends ConsumerStatefulWidget {
  const IpoScreen({super.key});

  @override
  ConsumerState<IpoScreen> createState() => _IpoScreenState();
}

class _IpoScreenState extends ConsumerState<IpoScreen> {
  int _selectedIndex = 0;
  final List<String> _tabs = [
    'Open',
    'Upcoming',
    'Closed',
    'Good IPO',
  ];

  @override
  Widget build(BuildContext context) {
    final ipoState = ref.watch(ipoProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.white),
        //   onPressed: () => Navigator.pop(context),
        // ),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'IPO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _tabs[_selectedIndex],
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
            onPressed: () => ref.read(ipoProvider.notifier).fetchIpos(),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          // Segmented Tab Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final isSelected = _selectedIndex == index;
                  final isGoodIpo = _tabs[index] == 'Good IPO';

                  return GestureDetector(
                    onTap: () => setState(() => _selectedIndex = index),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 6),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color:
                                isSelected ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                            border: isGoodIpo
                                ? Border.all(
                                    color: AppColors.neonGreen
                                        .withValues(alpha: 0.3),
                                    width: 1)
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _tabs[index],
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.black
                                  : (isGoodIpo
                                      ? AppColors.neonGreen
                                      : AppColors.textSecondary),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (isGoodIpo)
                          Positioned(
                            top: -2,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.neonGreen,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'New',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ipoState.isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.neonPurple))
                : _buildTabContent(ipoState),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(IpoState state) {
    List<IpoItem> ipos = [];
    if (_selectedIndex == 0) {
      ipos = state.openIpos.reversed.toList();
    } else if (_selectedIndex == 1) {
      ipos = state.upcomingIpos;
    } else if (_selectedIndex == 2) {
      ipos = state.closedIpos;
    } else {
      ipos = state.goodIpos;
    }

    if (ipos.isEmpty && !state.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 64, color: Colors.white.withValues(alpha: 0.1)),
            const SizedBox(height: 16),
            const Text(
              'No IPOs found',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        if (_selectedIndex == 3) // Good IPO Summary Card
          SliverToBoxAdapter(
            child: _buildGoodIpoSummary(state.goodIpos),
          ),
        // SliverToBoxAdapter(
        //   child: _buildSortFilterRow(),
        // ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final ipo = ipos[index];
                return GestureDetector(
                  onTap: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => IpoDetailScreen(ipoId: ipo.id),
                    //   ),
                    // );
                  },
                  child: _buildIpoCard(ipo, index + 1),
                );
              },
              childCount: ipos.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: _HowWeCalculateFooter(),
          ),
        ),
      ],
    );
  }

  Widget _buildGoodIpoSummary(List<IpoItem> goodIpos) {
    double totalPremium = 0;
    for (var ipo in goodIpos) {
      final gmpPercentage =
          (ipo.gmpValue!.toInt() / ipo.maximumPrice.toInt()) * 100;
      totalPremium += gmpPercentage ?? 0;
    }
    final avgGain = goodIpos.isEmpty ? 0.0 : totalPremium / goodIpos.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neonGreen.withValues(alpha: 0.2),
            Colors.black.withValues(alpha: 0.3)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.neonGold.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_rounded,
                color: AppColors.neonGold, size: 28),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good IPO',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'Top IPOs with high profit potential',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${avgGain.toStringAsFixed(1)}%',
                style: const TextStyle(
                    color: AppColors.neonGreen,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              const Text(
                'Avg. Est. Gain',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(width: 8),
          const Icon(Icons.trending_up, color: AppColors.neonGreen, size: 24),
        ],
      ),
    );
  }

  Widget _buildSortFilterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bgDarkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: const Row(
              children: [
                Text('Sort by: Profit Potential',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
                SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down,
                    color: Colors.white70, size: 16),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bgDarkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: const Row(
              children: [
                Icon(Icons.filter_list_rounded, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text('Filter',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIpoCard(IpoItem ipo, int rank) {
    final statusColor = _getStatusColor(ipo.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Rank and Logo
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ipo.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Symbol: ${ipo.symbol}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ipo.status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 8,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_selectedIndex == 3)
                    Text(
                      'GMP: ${ipo.estGainText}',
                      style: const TextStyle(
                          color: AppColors.neonGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 3x2 or 3x3 Grid
          Row(
            children: [
              Expanded(
                  child: _buildGridMetric('Price Range',
                      '₹${ipo.minimumPrice.toInt()} - ₹${ipo.maximumPrice.toInt()}')),
              Expanded(
                  child: _buildGridMetric(
                      'Est. Listing Price', '₹${ipo.estListingPrice.toInt()}')),
              Expanded(
                  child: _buildGridMetric(
                      'Subscription', '${ipo.totalSubscription.toString()}x')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildGridMetric('Issue Size',
                      '₹${ipo.issueSize?.toInt().toString()} Cr')),
              Expanded(
                  child: _buildGridMetric(
                      'Start Date', _formatDateShort(ipo.biddingStartDate))),
              Expanded(
                  child: _buildGridMetric(
                      'End Date', _formatDateShort(ipo.biddingEndDate))),
            ],
          ),
          if (ipo.listingDate != null && ipo.listingDate!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildGridMetric(
                        'Listing Date', _formatDateShort(ipo.listingDate!))),
                const Expanded(child: SizedBox()),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
          const SizedBox(height: 24),
          const Divider(color: Colors.white10),
          const SizedBox(height: 16),

          // Profit Potential
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profit Potential',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              Row(
                children: [
                  ...List.generate(5, (index) {
                    return Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: index < ipo.profitPotentialRating
                          ? AppColors.neonGold
                          : Colors.white.withValues(alpha: 0.05),
                    );
                  }),
                  const SizedBox(width: 8),
                  Text(
                    ipo.profitPotentialLabel,
                    style: const TextStyle(
                        color: AppColors.neonGold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  String _formatDateShort(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return AppColors.neonGreen;
      case 'upcoming':
        return AppColors.neonGold;
      case 'closed':
        return AppColors.neonRed;
      default:
        return Colors.white;
    }
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const IpoScreen(),
    ),
  );
}

class _HowWeCalculateFooter extends StatefulWidget {
  const _HowWeCalculateFooter();

  @override
  State<_HowWeCalculateFooter> createState() => __HowWeCalculateFooterState();
}

class __HowWeCalculateFooterState extends State<_HowWeCalculateFooter> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb_outline_rounded,
                    color: AppColors.neonGreen, size: 20),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How we calculate?',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Profit Potential is based on GMP %, Issue Size, Market Sentiment',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white70),
              ],
            ),
            if (_isExpanded) ...[
              const SizedBox(height: 12),
              const Divider(color: Colors.white10),
              const SizedBox(height: 12),
              const Text(
                'Our rating algorithm analyzes Gray Market Premium (GMP), subscriber interest, and industry strength to give you a clear picture of listing gains.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
