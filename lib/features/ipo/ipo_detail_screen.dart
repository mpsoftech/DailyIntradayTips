import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/models/ipo_detail.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_provider.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

final ipoDetailProvider =
    FutureProvider.family<IpoDetail?, String>((ref, id) async {
  final service = ref.watch(marketDataServiceProvider);
  return service.fetchIpoDetail(id);
});

class IpoDetailScreen extends ConsumerWidget {
  final String ipoId;
  const IpoDetailScreen({super.key, required this.ipoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(ipoDetailProvider(ipoId));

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
          'IPO Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: detailAsync.when(
        data: (detail) {
          if (detail == null) {
            return const Center(
                child: Text('IPO not found',
                    style: TextStyle(color: Colors.white)));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(detail),
                const SizedBox(height: 24),
                _buildSummaryGrid(detail),
                const SizedBox(height: 24),
                const Text(
                  'IPO Timeline',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildTimeline(detail),
                const SizedBox(height: 24),
                _buildQuickTabs(),
                const SizedBox(height: 24),
                _buildGmpSection(detail),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.neonPurple)),
        error: (err, stack) => Center(
            child:
                Text('Error: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }

  Widget _buildHeader(IpoDetail detail) {
    final minInvestment = detail.lotSize * detail.maximumPrice;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.business, color: Colors.white70),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildSmallBadge(
                            'Mainboard',
                            AppColors.neonPurple.withValues(alpha: 0.2),
                            AppColors.neonPurple),
                        const SizedBox(width: 8),
                        _buildSmallBadge(
                            'LIVE',
                            AppColors.neonRed.withValues(alpha: 0.2),
                            AppColors.neonRed),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('MINIMUM INVESTMENT',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    '₹${NumberFormat('#,##,###').format(minInvestment)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.neonGreen,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('LOT SIZE',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    '${detail.lotSize} Shares',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallBadge(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style:
            TextStyle(color: textCol, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSummaryGrid(IpoDetail detail) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _buildSummaryItem(Icons.calendar_month, 'IPO DATES',
                      '${_formatDate(detail.biddingStartDate)} - ${_formatDate(detail.biddingEndDate)}')),
              Expanded(
                  child: _buildSummaryItem(Icons.currency_rupee, 'PRICE BAND',
                      '₹${detail.minimumPrice.toInt()}-${detail.maximumPrice.toInt()}')),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _buildSummaryItem(Icons.bar_chart, 'ISSUE SIZE',
                      '₹${detail.issueSize.toStringAsFixed(2)} Cr')),
              Expanded(
                  child: _buildSummaryItem(
                      Icons.swap_horiz, 'LISTING AT', detail.listingExchange)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.neonBlue),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildTimeline(IpoDetail detail) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          _buildTimelineRow(
              'Offer Open', _formatDate(detail.biddingStartDate), true),
          _buildTimelineDivider(),
          _buildTimelineRow(
              'Offer Close', _formatDate(detail.biddingEndDate), false),
          _buildTimelineDivider(),
          _buildTimelineRow('Basis of Allotment',
              _formatDate(detail.timeline.allotmentDate ?? ''), false),
          _buildTimelineDivider(),
          _buildTimelineRow('Initiation of Refunds',
              _formatDate(detail.timeline.refundInitiationDate ?? ''), false),
          _buildTimelineDivider(),
          _buildTimelineRow('Credit of Shares',
              _formatDate(detail.timeline.allotmentDate ?? ''), false),
          _buildTimelineDivider(),
          _buildTimelineRow('Listing Date',
              _formatDate(detail.timeline.listingDate ?? ''), false),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(String title, String date, bool isCompleted) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? AppColors.neonGreen : AppColors.bgDarkSurface,
            border: Border.all(
                color: isCompleted ? AppColors.neonGreen : Colors.white24,
                width: 2),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ),
        Text(date,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
      ],
    );
  }

  Widget _buildTimelineDivider() {
    return Container(
      margin: const EdgeInsets.only(left: 5),
      height: 20,
      width: 2,
      color: Colors.white10,
    );
  }

  Widget _buildQuickTabs() {
    final tabs = [
      'GMP Today',
      'Subscription',
      'IPO Details',
      'Lot Size',
      'Reservation',
      'Financials'
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isFirst = index == 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isFirst ? AppColors.neonPurple : AppColors.bgDarkCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isFirst ? AppColors.neonPurple : Colors.white10),
            ),
            child: Text(
              tabs[index],
              style: TextStyle(
                fontSize: 13,
                fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
                color: isFirst ? Colors.white : AppColors.textSecondary,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGmpSection(IpoDetail detail) {
    final gmp = detail.gmpValue ?? 0;
    final premium = detail.premiumPercentage ?? 0;
    final upperBand = detail.maximumPrice;
    final estListing = upperBand + gmp;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neonPurple.withValues(alpha: 0.1),
            AppColors.bgDarkCard
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UNOFFICIAL PRE-LISTING INDICATOR',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.neonPurple,
                letterSpacing: 1),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.auto_graph, color: AppColors.neonGold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${detail.name} GMP Today: ₹${gmp.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${detail.name} IPO GMP today is ₹${gmp.toStringAsFixed(0)} per share (a ${premium.toStringAsFixed(0)}% premium over the upper price band). The indicative listing price is ₹${estListing.toStringAsFixed(0)}.',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildGmpStat('Current GMP', '₹${gmp.toStringAsFixed(0)}',
                  AppColors.neonGreen),
              _buildGmpStat('GMP %', '${premium.toStringAsFixed(0)}%',
                  AppColors.neonGreen),
              _buildGmpStat(
                  'Upper Band', '₹${upperBand.toInt()}', Colors.white),
              _buildGmpStat(
                  'Est. Listing', '₹${estListing.toInt()}', AppColors.neonBlue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGmpStat(String label, String value, Color valueCol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: valueCol)),
      ],
    );
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'TBA';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const IpoDetailScreen(ipoId: 'mock_ipo'),
    ),
  );
}
