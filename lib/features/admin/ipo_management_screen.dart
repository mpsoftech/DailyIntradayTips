import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/models/ipo_item.dart';
import '../../core/network/market_data_service.dart';
import '../../core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../home/home_provider.dart';

class IpoManagementScreen extends ConsumerStatefulWidget {
  const IpoManagementScreen({super.key});

  @override
  ConsumerState<IpoManagementScreen> createState() =>
      _IpoManagementScreenState();
}

class _IpoManagementScreenState extends ConsumerState<IpoManagementScreen> {
  bool _isLoading = false;
  List<IpoItem> _ipos = [];

  @override
  void initState() {
    super.initState();
    _loadIpos();
  }

  Future<void> _loadIpos() async {
    setState(() => _isLoading = true);
    final service = ref.read(marketDataServiceProvider);
    final results = await service.getAllIposFromFirestore();
    setState(() {
      _ipos = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('IPO Management',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: AppColors.neonBlue),
            onPressed: _syncFromApi,
            tooltip: 'Sync from Upstox API',
          ),
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.neonGreen),
            onPressed: () => _showEditIpoDialog(),
            tooltip: 'Add IPO Manually',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ipos.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _ipos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _buildIpoCard(_ipos[index]),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.trending_down_rounded,
              size: 64, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 16),
          const Text('No IPOs managed in Firestore',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _syncFromApi,
            icon: const Icon(Icons.sync),
            label: const Text('Pull from Upstox API'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIpoCard(IpoItem ipo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ipo.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Text(ipo.symbol,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              _buildStatusBadge(ipo.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildSmallInfo('Price', '₹${ipo.maximumPrice}'),
              const SizedBox(width: 24),
              _buildSmallInfo('GMP', '₹${ipo.gmpValue ?? 0}'),
              const SizedBox(width: 24),
              _buildSmallInfo('End', ipo.biddingEndDate),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showEditIpoDialog(ipo: ipo),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.neonBlue,
                    side: const BorderSide(color: AppColors.neonBlue),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => _confirmDelete(ipo),
                icon: const Icon(Icons.delete_outline, color: AppColors.red),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.red.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'open':
        color = AppColors.neonGreen;
        break;
      case 'upcoming':
        color = AppColors.neonGold;
        break;
      case 'closed':
        color = AppColors.neonRed;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(status.toUpperCase(),
          style: TextStyle(
              color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSmallInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> _syncFromApi() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(marketDataServiceProvider);
      final statuses = ['open', 'upcoming', 'closed'];

      for (var status in statuses) {
        // Fetch directly from API using the logic we'll add to service
        final results = await service.fetchIposFromApi(status);
        for (var ipo in results) {
          await service.saveIpoToFirestore(ipo);
        }
      }

      await _loadIpos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Successfully synced from Upstox')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Sync failed: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showEditIpoDialog({IpoItem? ipo}) {
    final bool isEdit = ipo != null;
    final nameController = TextEditingController(text: ipo?.name ?? '');
    final symbolController = TextEditingController(text: ipo?.symbol ?? '');
    final minPriceController =
        TextEditingController(text: ipo?.minimumPrice.toString() ?? '0');
    final maxPriceController =
        TextEditingController(text: ipo?.maximumPrice.toString() ?? '0');
    final gmpController =
        TextEditingController(text: ipo?.gmpValue?.toString() ?? '0');
    String selectedStatus = ipo?.status.toLowerCase() ?? 'open';
    String biddingStart = ipo?.biddingStartDate ?? '';
    String biddingEnd = ipo?.biddingEndDate ?? '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgDarkCard,
          title: Text(isEdit ? 'Edit IPO' : 'Add IPO',
              style: const TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(nameController, 'Company Name'),
                const SizedBox(height: 12),
                _buildTextField(symbolController, 'Symbol'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _buildTextField(minPriceController, 'Min Price',
                            keyboardType: TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildTextField(maxPriceController, 'Max Price',
                            keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTextField(gmpController, 'GMP Value',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                _buildDropdown(
                  ['open', 'upcoming', 'closed'],
                  selectedStatus,
                  (val) => setDialogState(() => selectedStatus = val!),
                ),
                const SizedBox(height: 12),
                _buildDatePickerTile('Bidding Start', biddingStart, (date) {
                  setDialogState(() => biddingStart = date);
                }),
                const SizedBox(height: 12),
                _buildDatePickerTile('Bidding End', biddingEnd, (date) {
                  setDialogState(() => biddingEnd = date);
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final newItem = IpoItem(
                  id: isEdit
                      ? ipo.id
                      : DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  symbol: symbolController.text,
                  status: selectedStatus,
                  minimumPrice: double.tryParse(minPriceController.text) ?? 0.0,
                  maximumPrice: double.tryParse(maxPriceController.text) ?? 0.0,
                  gmpValue: double.tryParse(gmpController.text),
                  biddingStartDate: biddingStart,
                  biddingEndDate: biddingEnd,
                  premiumPercentage:
                      (double.tryParse(gmpController.text) ?? 0) /
                          (double.tryParse(maxPriceController.text) ?? 1) *
                          100,
                );

                await ref
                    .read(marketDataServiceProvider)
                    .saveIpoToFirestore(newItem);
                Navigator.pop(context);
                _loadIpos();
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.neonBlue),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdown(
      List<String> options, String current, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: current,
          dropdownColor: AppColors.bgDarkCard,
          isExpanded: true,
          style: const TextStyle(color: Colors.white),
          items: options
              .map((e) =>
                  DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildDatePickerTile(
      String label, String current, Function(String) onPicked) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(current) ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          onPicked(DateFormat('yyyy-MM-dd').format(picked));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            Text(current.isEmpty ? 'Select Date' : current,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(IpoItem ipo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Delete IPO', style: TextStyle(color: Colors.white)),
        content: Text('Remove ${ipo.name} from management?',
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await ref
                  .read(marketDataServiceProvider)
                  .deleteIpoFromFirestore(ipo.id);
              Navigator.pop(context);
              _loadIpos();
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }
}
