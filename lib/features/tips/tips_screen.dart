import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/quote.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_provider.dart';
import '../../core/models/tip.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';

import '../../core/widgets/banner_ad_widget.dart';
import '../membership/membership_dialog.dart';

import '../profile/profile_provider.dart';
import '../../core/providers/view_tracker_provider.dart';
import '../../core/providers/notification_providers.dart';
import '../../core/utils/date_utils.dart';
import '../../shared/widgets/tip_card.dart';
import '../search/search_provider.dart';
import '../../core/models/stock_item.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class TipsScreen extends ConsumerStatefulWidget {
  const TipsScreen({super.key});

  @override
  ConsumerState<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Intraday',
    'Short Term',
    'Long Term'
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                children: [
                  if (Navigator.canPop(context))
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back,
                              color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                  const Text(
                    'Stock Market Tips',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'MontserratSemiBold',
                    ),
                  ),
                ],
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
                      DITDateUtils.formatTipDateTime(DateTime.now()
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
            // const Expanded(
            //   child: Text(
            //     'Become Pro Member',
            //     style: TextStyle(
            //       color: Color(0xFF6B4200),
            //       fontWeight: FontWeight.bold,
            //       fontSize: 16,
            //     ),
            //   ),
            // ),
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
    return TipCard(
      tip: tip,
      quote: quote,
      isAdmin: isAdmin,
      onToggleTarget: () => ref
          .read(marketDataServiceProvider)
          .updateTipTargetStatus(tip.company, !tip.targetDone),
      onEdit: () => _showAddTipDialog(context, existingTip: tip),
      onDelete: () => _confirmDelete(context, tip.company),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const TipsScreen(),
    ),
  );
}
