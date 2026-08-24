import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/ad_service.dart';
import '../profile/profile_provider.dart';
import 'reward_provider.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class RewardScreen extends ConsumerStatefulWidget {
  const RewardScreen({super.key});

  @override
  ConsumerState<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends ConsumerState<RewardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _rotation = 0.0;

  final List<Map<String, dynamic>> _segments = [
    {'label': '50\nCoins', 'value': 50, 'color': const Color(0xFFE91E63)},
    {
      'label': 'Better Luck\nNext Time',
      'value': 0,
      'color': const Color(0xFF303F9F)
    },
    {'label': '20\nCoins', 'value': 20, 'color': const Color(0xFF1976D2)},
    {'label': 'Win\nReward', 'value': 5, 'color': const Color(0xFF283593)},
    {
      'label': 'Free Premium\n1 Day',
      'value': 0,
      'color': const Color(0xFF1A237E)
    },
    {'label': '200\nDiscount', 'value': 0, 'color': const Color(0xFF3F51B5)},
    {'label': '10%\nDiscount', 'value': 0, 'color': const Color(0xFF303F9F)},
  ];

  @override
  void initState() {
    super.initState();

    // Pre-load ads for non-premium users
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(userProvider).value;
      if (user != null && !user.isPremium) {
        AdService.instance.loadRewardedAd();
        AdService.instance.loadInterstitialAd();
      }
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutQuart,
    );

    _controller.addListener(() {
      setState(() {
        _rotation = _animation.value;
      });
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _handleSpinComplete();
      }
    });
  }

  void _handleSpinComplete() {
    ref.read(rewardProvider.notifier).setSpinning(false);

    // Calculate winning segment
    final finalRotation = _rotation % (2 * math.pi);
    final segmentAngle = (2 * math.pi) / _segments.length;

    // The top indicator is at -PI/2 (or 1.5 * PI).
    // We need to account for wheel rotation.
    int index = ((2 * math.pi - finalRotation) / segmentAngle).floor() %
        _segments.length;

    final winner = _segments[index];
    final coinReward = winner['value'] as int;

    final user = ref.read(userProvider).value;
    final isPremium = user?.isPremium ?? false;

    if (!isPremium) {
      // Show rewarded ad for non-premium users
      AdService.instance.showRewardedAd(
        onUserEarnedReward: () {
          _awardSpinPrize(coinReward, winner['label']);
        },
        onAdDismissed: () {
          // Ensure timestamp is updated even if they dismissed (to prevent infinite spins)
          if (coinReward == 0) {
            ref.read(rewardProvider.notifier).updateCoinsAfterSpin(0);
          }
        },
      );
    } else {
      _awardSpinPrize(coinReward, winner['label']);
    }
  }

  void _awardSpinPrize(int coinReward, String segmentLabel) {
    if (coinReward > 0) {
      ref.read(rewardProvider.notifier).updateCoinsAfterSpin(coinReward);
      _showResultDialog('Congratulations!', 'You won $coinReward coins!');
    } else {
      // Set the timestamp even if they won nothing or a discount
      ref.read(rewardProvider.notifier).updateCoinsAfterSpin(0);
      _showResultDialog('Result', segmentLabel.replaceAll('\n', ' '));
    }
  }

  void _showResultDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(message,
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Great!'),
          ),
        ],
      ),
    );
  }

  void _startSpin() {
    final rewardState = ref.read(rewardProvider);
    if (rewardState.nextSpinAvailableIn > Duration.zero ||
        rewardState.isSpinning) return;

    ref.read(rewardProvider.notifier).setSpinning(true);

    // Reset and spin multiple times + random offset
    _controller.reset();
    final random = math.Random();
    final double targetRotation =
        (math.pi * 10) + (random.nextDouble() * 2 * math.pi);

    _animation = Tween<double>(
      begin: 0.0,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutQuart,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    final rewardState = ref.watch(rewardProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Rewards',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined,
                color: AppColors.neonGold),
            onPressed: () {}, // History
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Coin Display
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Coins',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 14)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.stars,
                                color: AppColors.neonGold, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              '${userAsync.value?.coins ?? 0}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('History',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Spin Wheel Section
            _buildSpinWheelSection(rewardState),

            const SizedBox(height: 30),

            // Daily Reward Card
            _buildActionCard(
              title: 'Daily Rewards',
              subtitle: 'Collect daily rewards',
              buttonText: rewardState.canCollectDaily ? 'Collect' : 'Collected',
              icon: Icons.card_giftcard,
              onTap: rewardState.canCollectDaily
                  ? () {
                      final user = ref.read(userProvider).value;
                      if (user != null && !user.isPremium) {
                        AdService.instance.showInterstitialAd(
                            onAdDismissed: () {
                          ref
                              .read(rewardProvider.notifier)
                              .collectDailyReward();
                        });
                      } else {
                        ref.read(rewardProvider.notifier).collectDailyReward();
                      }
                    }
                  : null,
            ),

            // Refer & Earn Card
            _buildActionCard(
              title: 'Refer & Earn',
              subtitle: 'Invite friends & earn coins',
              buttonText: 'Invite Now',
              icon: Icons.emoji_events_outlined,
              onTap: () =>
                  ref.read(rewardProvider.notifier).shareReferralLink(),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSpinWheelSection(RewardState state) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer Glowing Circle
            Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.neonPurple.withOpacity(0.3), width: 8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonPurple.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
            ),

            // The Wheel
            Transform.rotate(
              angle: _rotation,
              child: CustomPaint(
                size: const Size(280, 280),
                painter: _SpinWheelPainter(segments: _segments),
              ),
            ),

            // Center Spin Button
            GestureDetector(
              onTap: _startSpin,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.neonPurple, Colors.deepPurple],
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.5), blurRadius: 10)
                  ],
                ),
                alignment: Alignment.center,
                child: const Text('SPIN',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ),
            ),

            // Top Arrow
            Positioned(
              top: 0,
              child: Transform.rotate(
                angle: math.pi,
                child: const Icon(Icons.navigation,
                    color: AppColors.neonGold, size: 30),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Timer
        if (state.nextSpinAvailableIn > Duration.zero)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Next spin available in: ',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                Text(
                  _formatDuration(state.nextSpinAvailableIn),
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)} : ${twoDigits(d.inMinutes.remainder(60))} : ${twoDigits(d.inSeconds.remainder(60))}";
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required String buttonText,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: onTap == null
                        ? Colors.grey.withOpacity(0.2)
                        : AppColors.neonPurple,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size(120, 40),
                  ),
                  child: Text(buttonText,
                      style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Icon(icon, color: AppColors.neonGold, size: 60),
        ],
      ),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const RewardScreen(),
    ),
  );
}

class _SpinWheelPainter extends CustomPainter {
  final List<Map<String, dynamic>> segments;

  _SpinWheelPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double radius = size.width / 2;
    final Rect rect =
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius);

    final double sweepAngle = (2 * math.pi) / segments.length;

    for (int i = 0; i < segments.length; i++) {
      final paint = Paint()
        ..color = segments[i]['color']
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, i * sweepAngle, sweepAngle, true, paint);

      // Draw Border
      final borderPaint = Paint()
        ..color = Colors.black.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawArc(rect, i * sweepAngle, sweepAngle, true, borderPaint);

      // Draw Text
      canvas.save();
      canvas.translate(centerX, centerY);
      canvas.rotate(i * sweepAngle + sweepAngle / 2);

      final textPainter = TextPainter(
        text: TextSpan(
          text: segments[i]['label'],
          style: const TextStyle(
              color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas,
          Offset(radius / 2 - textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }

    // Outer Rim
    final outerPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(Offset(centerX, centerY), radius, outerPaint);

    // Dots on Rim
    final dotPaint = Paint()..color = Colors.white;
    for (int i = 0; i < 24; i++) {
      final angle = (i * 2 * math.pi) / 24;
      canvas.drawCircle(
        Offset(centerX + radius * math.cos(angle),
            centerY + radius * math.sin(angle)),
        2,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
