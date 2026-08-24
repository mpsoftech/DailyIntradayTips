import 'package:flutter/material.dart';
import '../../core/models/tip.dart';
import '../../core/models/quote.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';

class TipCard extends StatelessWidget {
  final Tip tip;
  final Quote? quote;
  final bool isAdmin;
  final VoidCallback? onToggleTarget;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TipCard({
    super.key,
    required this.tip,
    this.quote,
    this.isAdmin = false,
    this.onToggleTarget,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final double entry =
        double.tryParse(tip.buyPrice.replaceAll('₹', '').trim()) ?? 0.0;
    final double targetPrice =
        double.tryParse(tip.price.replaceAll('₹', '').trim()) ?? 0.0;
    final double current = quote?.currentPrice ?? 0.0;

    final double roiPrice = tip.targetDone ? targetPrice : current;
    double roiValue = 0.0;
    if (entry > 0 && roiPrice > 0) {
      roiValue = ((roiPrice - entry) / entry) * 100;
      if (roiValue < -21.0) roiValue = -21.0;
    }

    final bool isProfit = roiValue >= 0;
    final String roiText =
        '${isProfit ? '+' : ''}${roiValue.toStringAsFixed(2)}%';
    final Color roiColor = isProfit ? AppColors.neonGreen : AppColors.neonRed;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Header: Category Badge & Admin Actions
          if (isAdmin) ...[
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.neonGreen.withValues(alpha: 0.5)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Intraday',
                        style: TextStyle(
                          color: AppColors.neonGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.check_circle_outline_rounded,
                          color: AppColors.neonGreen, size: 12),
                    ],
                  ),
                ),
                const Spacer(),
                //  if (isAdmin) ...[
                _buildAdminAction(
                  icon: tip.targetDone
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  color: tip.targetDone ? Colors.green : Colors.white24,
                  onTap: onToggleTarget,
                ),
                const SizedBox(width: 8),
                _buildAdminAction(
                  icon: Icons.edit_rounded,
                  color: Colors.blue,
                  onTap: onEdit,
                ),
                const SizedBox(width: 8),
                _buildAdminAction(
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.red,
                  onTap: onDelete,
                ),
                //],
              ],
            ),
            const SizedBox(height: 15),
          ],

          // 2. Hero Section: Name & Sparkline Card
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          tip.company,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.neonGreen.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tip.bs.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.neonGreen,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quote?.companyName ?? 'Equity Market',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              // Sparkline Container Card
              Container(
                width: 130,
                height: 70,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.03)),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _SparklinePainter(
                          history: quote?.history ?? [],
                          isProfit: isProfit,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: roiColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                                isProfit
                                    ? Icons.arrow_downward
                                    : Icons.arrow_downward,
                                color: roiColor,
                                size: 10),
                            const SizedBox(width: 2),
                            Text(
                              roiText,
                              style: TextStyle(
                                color: roiColor,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 3. Metrics Grid
          Row(
            children: [
              Expanded(
                  child: _buildMetricCard('ENTRY', '₹${tip.buyPrice}',
                      Icons.trending_up_rounded, AppColors.neonBlue)),
              const SizedBox(width: 6),
              Expanded(
                  child: _buildMetricCard(
                      'TARGET',
                      tip.price.isNotEmpty ? '₹${tip.price}' : '-',
                      Icons.track_changes_rounded,
                      AppColors.neonGreen,
                      isSuccess: tip.targetDone)),
              const SizedBox(width: 6),
              Expanded(
                  child: _buildMetricCard('SL', '₹${tip.stopLoss ?? '-'}',
                      Icons.shield_outlined, AppColors.neonGold)),
              const SizedBox(width: 6),
              Expanded(
                  child: _buildMetricCard('ROI', roiText,
                      Icons.pie_chart_outline_rounded, roiColor)),
            ],
          ),
          const SizedBox(height: 8),

          // 4. Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Views Section
                Expanded(
                  child: _buildFooterItem(
                    icon: Icons.remove_red_eye_rounded,
                    iconColor: AppColors.neonBlue,
                    title: tip.formattedViews,
                    subtitle: 'Views',
                  ),
                ),
                Container(
                    width: 1,
                    height: 24,
                    color: Colors.white.withValues(alpha: 0.05)),
                // Date Section
                Expanded(
                  child: _buildFooterItem(
                    icon: Icons.calendar_today_rounded,
                    iconColor: AppColors.neonPurple,
                    title:
                        DITDateUtils.formatTipDateTime(tip.time).split(',')[0],
                    subtitle:
                        DITDateUtils.formatTipDateTime(tip.time).contains(',')
                            ? DITDateUtils.formatTipDateTime(tip.time)
                                .split(',')[1]
                                .trim()
                            : '10:26 AM',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    double iconSize = 14,
    Color? titleColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: iconSize),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor ?? Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white24,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
      String label, String value, IconData icon, Color themeColor,
      {bool isSuccess = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: themeColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: themeColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: themeColor, size: 10),
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 9,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: isSuccess
                    ? AppColors.neonGreen
                    : (label == 'ROI' ? themeColor : Colors.white),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminAction({
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> history;
  final bool isProfit;

  _SparklinePainter({required this.history, this.isProfit = true});

  @override
  void paint(Canvas canvas, Size size) {
    if (history.isEmpty || history.length < 2) {
      _paintFallback(canvas, size);
      return;
    }

    final paint = Paint()
      ..color = isProfit ? AppColors.neonGreen : AppColors.neonRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    double min = history.first;
    double max = history.first;
    for (var p in history) {
      if (p < min) min = p;
      if (p > max) max = p;
    }

    final double range = max - min;
    final double stepX = size.width / (history.length - 1);

    for (int i = 0; i < history.length; i++) {
      final double x = i * stepX;
      final double y = range == 0
          ? size.height / 2
          : size.height - ((history[i] - min) / range * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  void _paintFallback(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isProfit
          ? AppColors.neonGreen.withValues(alpha: 0.3)
          : AppColors.neonRed.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    if (isProfit) {
      path.moveTo(0, size.height * 0.8);
      path.lineTo(size.width * 0.2, size.height * 0.6);
      path.lineTo(size.width * 0.4, size.height * 0.9);
      path.lineTo(size.width * 0.6, size.height * 0.4);
      path.lineTo(size.width * 0.8, size.height * 0.5);
      path.lineTo(size.width, size.height * 0.2);
    } else {
      path.moveTo(0, size.height * 0.2);
      path.lineTo(size.width * 0.2, size.height * 0.4);
      path.lineTo(size.width * 0.4, size.height * 0.1);
      path.lineTo(size.width * 0.6, size.height * 0.6);
      path.lineTo(size.width * 0.8, size.height * 0.5);
      path.lineTo(size.width, size.height * 0.8);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.isProfit != isProfit || oldDelegate.history != history;
}
