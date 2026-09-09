import 'package:dit_flutter/features/nifty_tips/nifty_tips_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/app_review_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/banner_ad_widget.dart';
import '../home/home_provider.dart';
import 'widgets/price_update_effect.dart';
import '../../core/models/tip.dart';
import '../../core/models/quote.dart';
import '../ipo/ipo_screen.dart';
import '../market_movers/market_movers_screen.dart';
import '../membership/membership_dialog.dart';
import '../notifications/notifications_screen.dart';
import '../search/search_screen.dart';
import '../tips/tips_screen.dart';
import '../watchlist/watchlist_screen.dart';
import '../rewards/reward_screen.dart';
import '../profile/profile_provider.dart';
import '../../shared/widgets/tip_card.dart';
import '../../core/models/user_model.dart';
import '../../core/router/auth_state.dart';
import '../../core/providers/view_tracker_provider.dart';
import '../../core/providers/notification_providers.dart';

// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.isAdmin;
    final userAsync = ref.watch(userProvider);
    final unreadNiftyCount = ref.watch(unreadNiftyTipsCountProvider);

    // Check for App Review
    userAsync.whenData((user) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppReviewService.instance.checkAndRequestReview(user);
      });
    });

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
                  userAsync.when(
                    data: (user) => _buildHeader(
                        context, ref, homeState.isMarketOpen, user),
                    loading: () => _buildHeader(
                        context, ref, homeState.isMarketOpen, null),
                    error: (_, __) => _buildHeader(
                        context, ref, homeState.isMarketOpen, null),
                  ),
                  const SizedBox(height: 16),
                  _buildMarketSentimentCard(homeState.averageChange),
                  const SizedBox(height: 16),
                  _buildIndicesRow(homeState.nifty, homeState.bankNifty),
                  if (!(userAsync.value?.isPremium ?? false)) ...[
                    const SizedBox(height: 16),
                    const BannerAdWidget(),
                    const SizedBox(height: 16),
                  ] else
                    const SizedBox(height: 24),
                  _buildSectionHeader('Today\'s Top Picks',
                      icon: Icons.local_fire_department_rounded,
                      iconColor: Colors.orange,
                      onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const TipsScreen()),
                          )),
                  const SizedBox(height: 12),
                  if (homeState.tips.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: homeState.tips.take(2).map((tip) {
                          final quote = homeState.quotes[tip.company];
                          final isLast = tip == homeState.tips.take(2).last;

                          // Track view
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            ref
                                .read(viewedTipsProvider.notifier)
                                .markAsViewed(tip.company);
                          });

                          return Padding(
                            padding: EdgeInsets.only(right: isLast ? 0 : 14),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.9,
                              child: _buildTopPickCard(
                                tip,
                                quote,
                                isAdmin: isAdmin,
                                onToggleTarget: (isDone) {
                                  ref
                                      .read(marketDataServiceProvider)
                                      .updateTipTargetStatus(
                                          tip.company, isDone);
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('My Watchlist',
                      icon: Icons.star_rounded,
                      iconColor: Colors.amber,
                      trailingText: 'Add stocks to track'),
                  const SizedBox(height: 12),
                  _buildWatchlistGrid(context, ref),
                  const SizedBox(height: 24),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Floating Buttons Group
            Positioned(
              bottom: 24,
              right: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // F&O Call Button
                  // _buildFAB(
                  //   icon: Icons.auto_graph_rounded,
                  //   onTap: () => Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  //         builder: (context) => const NiftyTipsScreen()),
                  //   ),
                  //   badgeCount: unreadNiftyCount,
                  //   label: 'F&O',
                  // ),
                  // const SizedBox(height: 16),
                  // Notification Button
                  _buildFAB(
                    icon: Icons.notifications_none_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const NotificationsScreen()),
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

  Widget _buildFAB({
    required IconData icon,
    required VoidCallback onTap,
    int badgeCount = 0,
    String? label,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.bgDark,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neonGold, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonGold.withValues(alpha: 0.2),
                        blurRadius: 10,
                      )
                    ]),
                child: Icon(icon, color: AppColors.neonGold, size: 28),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          if (label != null) ...[
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.neonGold,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, WidgetRef ref, bool isMarketOpen, UserModel? user) {
    final initial =
        user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'G';
    return Row(
      children: <Widget>[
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
          child: Text(
            initial,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Good Morning 👋',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              Text(
                user?.name ?? 'Guest User',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SearchScreen()),
                  ),
                  child: _buildHeaderIcon(Icons.search),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => MembershipDialog.show(context, ref),
                  child: _buildHeaderIcon(Icons.workspace_premium,
                      iconColor: AppColors.neonGold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isMarketOpen ? 'Market Open' : 'Market Closed',
              style: TextStyle(
                  color: isMarketOpen ? Colors.green : AppColors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderIcon(IconData icon, {Color iconColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: iconColor, size: 22),
    );
  }

  Widget _buildMarketSentimentCard(double avgChange) {
    final bool isBullish = avgChange >= 0;
    final int scoreValue = (avgChange.abs() * 100).toInt().clamp(0, 99);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isBullish
                ? Colors.green.withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.2),
            Colors.black.withValues(alpha: 0.3)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: isBullish
                ? Colors.green.withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBullish
                      ? 'Market is Bullish\nToday'
                      : 'Market is Bearish\nToday',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  isBullish
                      ? 'Opportunity is everywhere!'
                      : 'Be cautious with your trades.',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(isBullish ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              color: Colors.white24, size: 40),
          const SizedBox(width: 12),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.15),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background ring
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 4,
                    color: (isBullish ? Colors.green : Colors.red)
                        .withValues(alpha: 0.15),
                  ),
                ),

                // Progress ring
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    value: (scoreValue / 100).clamp(0.0, 1.0),
                    strokeWidth: 4,
                    strokeCap: StrokeCap.round,
                    color: isBullish ? Colors.green : Colors.red,
                  ),
                ),

                // Score text
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$scoreValue',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      isBullish ? 'Bullish\nScore' : 'Bearish\nScore',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildIndicesRow(Quote nifty, Quote bankNifty) {
    return Row(
      children: [
        Expanded(child: _buildIndexCard('NIFTY 50', nifty)),
        const SizedBox(width: 12),
        Expanded(child: _buildIndexCard('BANK NIFTY', bankNifty)),
      ],
    );
  }

  Widget _buildIndexCard(String title, Quote quote) {
    final bool isUp = quote.change >= 0;
    final color = isUp ? Colors.green : Colors.red;

    return PriceUpdateEffect(
      value: quote.currentPrice,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            Text('₹${quote.currentPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    color: color, size: 14),
                Expanded(
                  child: Text(
                      '${quote.change.toStringAsFixed(2)} (${quote.percentChange.toStringAsFixed(2)}%)',
                      style: TextStyle(color: color, fontSize: 11),
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title,
      {required IconData icon,
      required Color iconColor,
      String? trailingText,
      VoidCallback? onTap}) {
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
        GestureDetector(
          onTap: onTap,
          child: trailingText != null
              ? Text(trailingText,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12))
              : const Text('View All',
                  style: TextStyle(
                      color: AppColors.neonGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  Widget _buildTopPickCard(
    Tip tip,
    Quote? quote, {
    bool isAdmin = false,
    Function(bool)? onToggleTarget,
  }) {
    return PriceUpdateEffect(
      value: tip.targetDone ? 0.0 : (quote?.currentPrice ?? 0.0),
      child: TipCard(
        tip: tip,
        quote: quote,
        isAdmin: isAdmin,
        onToggleTarget: () => onToggleTarget?.call(!tip.targetDone),
      ),
    );
  }

  Widget _buildWatchlistGrid(BuildContext context, WidgetRef ref) {
    final unreadNiftyCount = ref.watch(unreadNiftyTipsCountProvider);

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WatchlistScreen()),
          ),
          child: _buildGridItem('Watchlist', Icons.add, AppColors.neonPurple),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const IpoScreen()),
          ),
          child: _buildGridItem('IPO', Icons.trending_up, AppColors.neonRed),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NiftyTipsScreen()),
          ),
          child: _buildGridItem(
            'Nifty Tips',
            Icons.stars,
            AppColors.neonGold,
            badgeCount: unreadNiftyCount,
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RewardScreen()),
          ),
          child: _buildGridItem(
              'Rewards', Icons.card_giftcard, AppColors.neonGold),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const MarketMoversScreen(initialIndex: 0)),
          ),
          child: _buildGridItem('Gainers', Icons.arrow_upward, Colors.green),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const MarketMoversScreen(initialIndex: 1)),
          ),
          child: _buildGridItem('Losers', Icons.arrow_downward, AppColors.red),
        ),
      ],
    );
  }

  Widget _buildGridItem(String title, IconData icon, Color color,
      {int badgeCount = 0}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(title,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          if (badgeCount > 0)
            Positioned(
              top: 8,
              right: 12,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: Alignment.center.x == 0 ? TextAlign.center : null,
                ),
              ),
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
      child: const HomeScreen(),
    ),
  );
}
