import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/models/quote.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_provider.dart';
import '../../core/models/tip.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';
import '../../core/services/notification_service.dart';

import '../../core/widgets/banner_ad_widget.dart';
import '../membership/membership_dialog.dart';

import '../profile/profile_provider.dart';
import '../../core/providers/view_tracker_provider.dart';
import '../../core/providers/notification_providers.dart';
import '../search/search_provider.dart';
import '../../core/models/stock_item.dart';

class TipsScreen extends ConsumerStatefulWidget {
  const TipsScreen({super.key});

  @override
  ConsumerState<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Long Term',
    'Short Term',
    'Intraday',
    'Special'
  ];

  @override
  void initState() {
    super.initState();
    // Reset unread count when screen is opened
    Future.delayed(Duration.zero, () {
      if (mounted) {
        ref.read(unreadTipsCountProvider.notifier).reset();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeProvider);
    final authState = ref.watch(authControllerProvider);
    final userAsync = ref.watch(userProvider);
    final isPremium = userAsync.value?.isPremium ?? false;
    final allTips = homeState.tips;

    // Filter tips based on selected category
    final tips = _selectedCategory == 'All'
        ? allTips
        : allTips.where((tip) => tip.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      floatingActionButton: authState.isAdmin
          ? FloatingActionButton(
              onPressed: () => _showAddTipDialog(context),
              backgroundColor: AppColors.neonPurple,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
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
                              : Colors.white.withValues(alpha: 0.05),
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
              child: homeState.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.neonPurple))
                  : tips.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lightbulb_outline_rounded,
                                  size: 64,
                                  color: Colors.white.withValues(alpha: 0.1)),
                              const SizedBox(height: 16),
                              Text(
                                'No $_selectedCategory tips available',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Check back later for new opportunities',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          key: const PageStorageKey('tips_list_view'),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: isPremium ? tips.length : tips.length + 2,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 24),
                          itemBuilder: (context, index) {
                            if (!isPremium) {
                              if (index == 0) return _buildMembershipBanner();
                              if (index == 2) return const BannerAdWidget();
                            }

                            final tipIndex = isPremium
                                ? index
                                : (index > 2 ? index - 2 : index - 1);

                            if (tipIndex < 0 || tipIndex >= tips.length) {
                              return const SizedBox.shrink();
                            }

                            final tip = tips[tipIndex];

                            // Track view
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              ref
                                  .read(viewedTipsProvider.notifier)
                                  .markAsViewed(tip.company);
                            });

                            final quote = homeState.quotes[tip.company];
                            return _buildTipCard(
                              tip: tip,
                              quote: quote,
                              isAdmin: authState.isAdmin,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTipDialog(BuildContext context, {Tip? existingTip}) {
    final companyController =
        TextEditingController(text: existingTip?.company ?? '');
    final bsController = TextEditingController(text: existingTip?.bs ?? 'BUY');
    final buyPriceController =
        TextEditingController(text: existingTip?.buyPrice ?? '');
    final targetController = TextEditingController(
        text: existingTip?.price.isNotEmpty == true ? existingTip!.price : '');
    final stopLossController =
        TextEditingController(text: existingTip?.stopLoss ?? '');
    String selectedCategoryInDialog = existingTip?.category ?? 'Intraday';
    bool targetDoneInDialog = existingTip?.targetDone ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgDarkCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(existingTip == null ? 'Add New Tip' : 'Edit Tip',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Company Symbol with Autocomplete
                  Autocomplete<StockItem>(
                    initialValue:
                        TextEditingValue(text: companyController.text),
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<StockItem>.empty();
                      }
                      final stocks = ref.read(searchProvider).allStocks;
                      return stocks.where((StockItem option) {
                        return option.symbol.toLowerCase().contains(
                                textEditingValue.text.toLowerCase()) ||
                            option.name
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase());
                      }).take(10);
                    },
                    displayStringForOption: (StockItem option) => option.symbol,
                    onSelected: (StockItem selection) {
                      companyController.text = selection.symbol;
                    },
                    fieldViewBuilder:
                        (context, controller, focusNode, onFieldSubmitted) {
                      // Sync external controller with autocomplete controller
                      if (companyController.text != controller.text &&
                          controller.text.isEmpty) {
                        controller.text = companyController.text;
                      }
                      controller.addListener(() {
                        companyController.text = controller.text;
                      });

                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        enabled: existingTip == null,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          labelText: 'Company Symbol',
                          hintText: 'e.g. RELIANCE',
                          labelStyle: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                          hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.2),
                              fontSize: 13),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppColors.neonPurple, width: 1.5),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: Colors.white.withValues(alpha: 0.05)),
                          ),
                        ),
                      );
                    },
                    optionsViewBuilder: (context, onSelected, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4.0,
                          color: AppColors.bgDarkCard,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.75,
                            constraints: const BoxConstraints(maxHeight: 200),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (BuildContext context, int index) {
                                final StockItem option =
                                    options.elementAt(index);
                                return ListTile(
                                  title: Text(option.symbol,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(option.name,
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12)),
                                  onTap: () => onSelected(option),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Category Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCategoryInDialog,
                        dropdownColor: AppColors.bgDarkCard,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down,
                            color: AppColors.textSecondary),
                        items: _categories
                            .where((c) => c != 'All')
                            .map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setDialogState(() {
                            selectedCategoryInDialog = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildDialogField(
                    controller: bsController,
                    label: 'Action',
                    hint: 'BUY or SELL',
                  ),
                  const SizedBox(height: 16),
                  _buildDialogField(
                    controller: buyPriceController,
                    label: 'Entry Price',
                    hint: 'e.g. 2450',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  _buildDialogField(
                    controller: targetController,
                    label: 'Target Price',
                    hint: 'e.g. 2500',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  _buildDialogField(
                    controller: stopLossController,
                    label: 'Stop Loss',
                    hint: 'e.g. 2400',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  // Target Done Toggle
                  Theme(
                    data: ThemeData(unselectedWidgetColor: Colors.white24),
                    child: CheckboxListTile(
                      title: const Text('Target Achieved',
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      value: targetDoneInDialog,
                      activeColor: AppColors.neonPurple,
                      checkColor: Colors.white,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (val) {
                        setDialogState(() {
                          targetDoneInDialog = val ?? false;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () async {
                if (companyController.text.isEmpty) return;

                final tipData = {
                  'company': companyController.text.toUpperCase(),
                  'bs': bsController.text.toUpperCase(),
                  'buyPrice': buyPriceController.text,
                  'price': targetController.text,
                  'stopLoss': stopLossController.text,
                  'sellRate': stopLossController.text,
                  'category': selectedCategoryInDialog,
                  'time': existingTip?.time ??
                      formatTipDateTime(DateTime.now()
                          .toUtc()
                          .millisecondsSinceEpoch
                          .toString()),
                  'views': existingTip?.views ?? 0,
                  'updatedAt': existingTip?.updatedAt ??
                      DateTime.now().millisecondsSinceEpoch,
                  'targetDone': targetDoneInDialog,
                };

                try {
                  final symbol = companyController.text.toUpperCase();
                  // Save to Firestore
                  await ApiClient.instance
                      .collection('Tips')
                      .doc(symbol)
                      .set(tipData);

                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: Text(existingTip == null ? 'Add Tip' : 'Update Tip'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String symbol) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Delete Tip', style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete the tip for $symbol?',
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ApiClient.instance
                    .collection('Tips')
                    .doc(symbol)
                    .delete();
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Delete Error: $e')),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle:
            const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        hintStyle:
            TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 13),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.neonPurple, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
    );
  }

  Widget _buildMembershipBanner() {
    return GestureDetector(
      onTap: () => MembershipDialog.show(context, ref),
      child: Container(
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
                'Become Pro Member',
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
      ),
    );
  }

  Widget _buildTipCard({
    required Tip tip,
    Quote? quote,
    bool isAdmin = false,
  }) {
    final double entry =
        double.tryParse(tip.buyPrice.replaceAll('₹', '').trim()) ?? 0.0;

    final double targetPrice =
        double.tryParse(tip.price.replaceAll('₹', '').trim()) ?? 0.0;

    final double current = quote?.currentPrice ?? 0.0;

// Price used for ROI calculation
    final double roiPrice = tip.targetDone ? targetPrice : current;

    double roiValue = 0.0;

    if (entry > 0 && roiPrice > 0) {
      roiValue = ((roiPrice - entry) / entry) * 100;

      // Maximum loss shown is -21%
      if (roiValue < -21.0) {
        roiValue = -21.0;
      }
    }

    final bool isProfit = roiValue >= 0;
    final String roi = '${roiValue.toStringAsFixed(2)}%';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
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
              if (isAdmin) ...[
                IconButton(
                  icon: Icon(
                    tip.targetDone
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                    color: tip.targetDone ? Colors.green : Colors.white24,
                    size: 20,
                  ),
                  onPressed: () => ref
                      .read(marketDataServiceProvider)
                      .updateTipTargetStatus(tip.company, !tip.targetDone),
                  tooltip: 'Mark Target Done',
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                  onPressed: () => _showAddTipDialog(context, existingTip: tip),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.delete, color: AppColors.red, size: 20),
                  onPressed: () => _confirmDelete(context, tip.company),
                ),
              ] else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.green.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Text(tip.category ?? 'High Confidence',
                          style: const TextStyle(
                              color: Colors.green, fontSize: 10)),
                      const SizedBox(width: 4),
                      const Icon(Icons.check_circle_outline,
                          color: Colors.green, size: 12),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                tip.company,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(tip.bs,
                    style: const TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              SizedBox(
                width: 80,
                height: 24,
                child: CustomPaint(
                  painter: _SparklinePainter(
                    history: quote?.history ?? [],
                    isProfit: isProfit,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPickDetail('Entry', '₹${tip.buyPrice}'),
              _buildPickDetail(
                  'Target', tip.price.isNotEmpty ? '₹${tip.price}' : '-',
                  showCheck: tip.targetDone),
              _buildPickDetail('SL', tip.stopLoss ?? '₹${tip.sellRate}'),
              _buildPickDetail('ROI', (isProfit ? '+' : '') + roi,
                  valueColor: isProfit ? Colors.green : Colors.red),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.visibility_outlined,
                  color: AppColors.textSecondary, size: 16),
              const SizedBox(width: 6),
              Text(tip.formattedViews,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
              const Spacer(),
              Text(
                formatTipDateTime(tip.time),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(Icons.info_outline, color: Colors.blue, size: 14),
              Icon(Icons.more_vert, color: Colors.blue, size: 14),
            ],
          ),
          Image.network(
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR6A5N_H-4-J6bK-vjZ_Vp0hB-v_9uL4p9uLw&s',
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

  String formatTipDateTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Today';
    }

    try {
      final timestamp = int.parse(value);

      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp).toLocal();

      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
    } catch (e) {
      return value;
    }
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
      ..color = isProfit ? Colors.green : Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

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
      // Flip Y since 0 is top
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
          ? Colors.green.withValues(alpha: 0.3)
          : Colors.red.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
