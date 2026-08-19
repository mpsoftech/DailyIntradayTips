import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/models/ipo_item.dart';
import '../../core/network/api_client.dart';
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
  List<IpoItem> _goodIpos = [];
  String _searchQuery = '';
  String _statusFilter = 'All';
  Map<String, dynamic>? _syncStats;

  @override
  void initState() {
    super.initState();
    _loadIpos();
    _loadSyncStats();
  }

  Future<void> _loadIpos() async {
    setState(() => _isLoading = true);
    final service = ref.read(marketDataServiceProvider);

    // Fetch from both collections
    final allActiveResults = await service.getAllIposFromFirestore();
    _goodIpos = await service.fetchGoodIposFromFirestore();

    // Merge logic: Map to keep track of combined results by ID
    final Map<String, IpoItem> mergedMap = {};

    // 1. Add all from main collection
    for (var ipo in allActiveResults) {
      mergedMap[ipo.id] = ipo;
    }

    // 2. Add all from Good collection (ensures they stay visible even if deleted from main)
    for (var ipo in _goodIpos) {
      // If it exists in main, ensure isGoodIpo is true.
      // If it DOESN'T exist in main, add it from the Good collection.
      mergedMap[ipo.id] = ipo.copyWith(isGoodIpo: true);
    }

    setState(() {
      _ipos = mergedMap.values.toList();
      _isLoading = false;
    });
  }

  Future<void> _loadSyncStats() async {
    final snapshot = await ApiClient.instance.doc('AdminStats/ipoSync').get();
    if (snapshot.exists) {
      setState(() => _syncStats = snapshot.data() as Map<String, dynamic>);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _statusFilter == 'Good' ? _goodIpos : _ipos;
    final filteredIpos = filtered.where((ipo) {
      final matchesSearch =
          ipo.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              ipo.symbol.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesStatus = false;
      if (_statusFilter == 'All') {
        matchesStatus = true;
      } else if (_statusFilter == 'Good') {
        matchesStatus = ipo.isGoodIpo;
      } else {
        matchesStatus = ipo.status.toLowerCase() == _statusFilter.toLowerCase();
      }
      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('IPO Management',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.sync,
                color: _isLoading ? Colors.grey : AppColors.neonBlue),
            onPressed: _isLoading ? null : _syncFromApi,
            tooltip: 'Sync Now',
          ),
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.neonGreen),
            onPressed: () => _showEditIpoDialog(),
            tooltip: 'Add IPO Manually',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSyncStatusHeader(),
          _buildMetricsDashboard(),
          _buildFilters(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredIpos.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredIpos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _buildIpoCard(filteredIpos[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatusHeader() {
    if (_syncStats == null) return const SizedBox.shrink();
    final lastSync =
        (_syncStats!['lastSuccessfulSync'] as Timestamp?)?.toDate();
    final timeStr = lastSync != null
        ? DateFormat('dd MMM, hh:mm a').format(lastSync)
        : 'Never';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.neonBlue.withValues(alpha: 0.1),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.neonBlue, size: 14),
          const SizedBox(width: 8),
          Text(
            'Last API Sync: $timeStr | Added: ${_syncStats!['recordsAdded'] ?? 0} | Updated: ${_syncStats!['recordsUpdated'] ?? 0}',
            style: const TextStyle(color: AppColors.neonBlue, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsDashboard() {
    final openCount =
        _ipos.where((i) => i.status.toLowerCase() == 'open').length;
    final upcomingCount =
        _ipos.where((i) => i.status.toLowerCase() == 'upcoming').length;
    final goodCount = _goodIpos.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          _buildMetricItem('Total', '${_ipos.length}', Colors.white, () {
            setState(() => _statusFilter = 'All');
          }),
          const SizedBox(width: 8),
          _buildMetricItem('Open', '$openCount', AppColors.neonGreen, () {
            setState(() => _statusFilter = 'Open');
          }),
          const SizedBox(width: 8),
          _buildMetricItem('Upcoming', '$upcomingCount', AppColors.neonGold,
              () {
            setState(() => _statusFilter = 'Upcoming');
          }),
          const SizedBox(width: 8),
          _buildMetricItem('Good', '$goodCount', AppColors.neonCyan, () {
            setState(() => _statusFilter = 'Good');
          }),
        ],
      ),
    );
  }

  Widget _buildMetricItem(
      String label, String value, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.bgDarkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: _statusFilter == label ||
                        (_statusFilter == 'All' && label == 'Total')
                    ? color.withValues(alpha: 0.5)
                    : color.withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      color: color, fontSize: 16, fontWeight: FontWeight.bold)),
              Text(label,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 9)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: const TextStyle(color: Colors.white, fontSize: 13),
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search symbol...',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon:
                    const Icon(Icons.search, size: 18, color: Colors.white24),
                filled: true,
                fillColor: AppColors.bgDarkCard,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.bgDarkCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String>(
              value: _statusFilter,
              dropdownColor: AppColors.bgDarkCard,
              underline: const SizedBox(),
              style: const TextStyle(color: Colors.white, fontSize: 12),
              items: ['All', 'Open', 'Upcoming', 'Closed', 'Good']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) => setState(() => _statusFilter = val!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIpoCard(IpoItem ipo) {
    final bool isApi = ipo.source == 'api';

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
                    Row(
                      children: [
                        Flexible(
                          child: Text(ipo.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 4),
                        if (!isApi)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color:
                                    AppColors.neonPurple.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4)),
                            child: const Text('MANUAL',
                                style: TextStyle(
                                    color: AppColors.neonPurple,
                                    fontSize: 7,
                                    fontWeight: FontWeight.bold)),
                          ),
                        if (ipo.isGoodIpo)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color:
                                    AppColors.neonGreen.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4)),
                            child: const Text('GOOD',
                                style: TextStyle(
                                    color: AppColors.neonGreen,
                                    fontSize: 7,
                                    fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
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
              _buildSmallInfo('Score', '${ipo.profitScore}',
                  color: _getScoreColor(ipo.profitScore)),
              const Spacer(),
              IconButton(
                onPressed: () => _toggleGoodStatus(ipo),
                icon: Icon(
                  ipo.isGoodIpo
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: ipo.isGoodIpo ? AppColors.neonGold : Colors.white24,
                  size: 24,
                ),
                tooltip: 'Toggle Good IPO',
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Updated',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 8)),
                  Text(_formatRelativeDate(ipo.lastSyncAt),
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 10)),
                ],
              ),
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
                  child: const Text('Edit / Override'),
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

  Color _getScoreColor(int score) {
    if (score >= 75) return AppColors.neonGreen;
    if (score >= 60) return AppColors.neonCyan;
    if (score >= 40) return AppColors.neonGold;
    return AppColors.neonRed;
  }

  String _formatRelativeDate(DateTime? date) {
    if (date == null) return 'N/A';
    final diff = DateTime.now().difference(date);
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('dd MMM').format(date);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 64, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 16),
          const Text('No matching IPOs found',
              style: TextStyle(color: AppColors.textSecondary)),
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

  Widget _buildSmallInfo(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
        Text(value,
            style: TextStyle(
                color: color ?? Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> _toggleGoodStatus(IpoItem ipo) async {
    final bool newStatus = !ipo.isGoodIpo;
    try {
      await ApiClient.instance
          .updateIpoManual(ipo.id, {'is_good_ipo': newStatus});

      final service = ref.read(marketDataServiceProvider);
      if (newStatus) {
        await service.saveGoodIpoToFirestore(ipo);
      } else {
        await service.deleteGoodIpoFromFirestore(ipo.id);
      }

      _loadIpos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(newStatus
              ? '${ipo.symbol} marked as Good IPO'
              : '${ipo.symbol} removed from Good IPOs'),
          duration: const Duration(seconds: 1),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to toggle status: $e')));
      }
    }
  }

  Future<void> _syncFromApi() async {
    setState(() => _isLoading = true);
    try {
      await ApiClient.instance.syncIpoData();
      await _loadIpos();
      await _loadSyncStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Successfully synced with Upstox API')));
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
    // We'll update this to a dedicated screen later if needed,
    // but for now, let's enhance the existing dialog with overrides.
    final bool isEdit = ipo != null;
    final nameController = TextEditingController(text: ipo?.name ?? '');
    final symbolController = TextEditingController(text: ipo?.symbol ?? '');
    final minPriceController =
        TextEditingController(text: ipo?.minimumPrice.toString() ?? '0');
    final maxPriceController =
        TextEditingController(text: ipo?.maximumPrice.toString() ?? '0');
    final issueSizeController =
        TextEditingController(text: ipo?.issueSize?.toString() ?? '0');
    final gmpController =
        TextEditingController(text: ipo?.gmpValue?.toString() ?? '0');
    String selectedStatus = ipo?.status.toLowerCase() ?? 'open';
    String biddingStart = ipo?.biddingStartDate ?? '';
    String biddingEnd = ipo?.biddingEndDate ?? '';
    String listingDate = ipo?.listingDate ?? '';
    bool featured = ipo?.featured ?? false;
    bool isGoodIpo = ipo?.isGoodIpo ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgDarkCard,
          title: Text(isEdit ? 'Edit / Override IPO' : 'Add IPO',
              style: const TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isEdit)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Editing this will create a manual override that will not be overwritten by API sync.',
                      style:
                          TextStyle(color: AppColors.neonPurple, fontSize: 10),
                    ),
                  ),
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
                _buildTextField(issueSizeController, 'Issue Size (Cr)',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                _buildTextField(gmpController, 'GMP Value (Manual)',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                _buildDropdown(
                  ['open', 'upcoming', 'closed', 'listed'],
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
                const SizedBox(height: 12),
                _buildDatePickerTile('Listing Date', listingDate, (date) {
                  setDialogState(() => listingDate = date);
                }),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Featured IPO',
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                  value: featured,
                  onChanged: (val) => setDialogState(() => featured = val),
                  activeColor: AppColors.neonPurple,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  title: const Text('Good IPO',
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                  subtitle: const Text('Manual move to Good IPO tab',
                      style: TextStyle(color: Colors.white24, fontSize: 10)),
                  value: isGoodIpo,
                  onChanged: (val) => setDialogState(() => isGoodIpo = val),
                  activeColor: AppColors.neonGreen,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final Map<String, dynamic> updateData = {
                  'name': nameController.text,
                  'symbol': symbolController.text,
                  'status': selectedStatus,
                  'minimum_price':
                      double.tryParse(minPriceController.text) ?? 0.0,
                  'maximum_price':
                      double.tryParse(maxPriceController.text) ?? 0.0,
                  'issue_size':
                      double.tryParse(issueSizeController.text) ?? 0.0,
                  'gmp_value': double.tryParse(gmpController.text),
                  'bidding_start_date': biddingStart,
                  'bidding_end_date': biddingEnd,
                  'listing_date': listingDate,
                  'featured': featured,
                  'is_good_ipo': isGoodIpo,
                };

                final service = ref.read(marketDataServiceProvider);

                if (isEdit) {
                  await ApiClient.instance.updateIpoManual(ipo.id, updateData);

                  // Also update or delete from GoodIPOs collection
                  if (isGoodIpo) {
                    final updatedIpo = IpoItem.fromJson({
                      ...ipo.toJson(),
                      ...updateData,
                    });
                    await service.saveGoodIpoToFirestore(updatedIpo);
                  } else {
                    await service.deleteGoodIpoFromFirestore(ipo.id);
                  }
                } else {
                  // Fallback for new manual IPO
                  final newItem = IpoItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameController.text,
                    symbol: symbolController.text,
                    status: selectedStatus,
                    minimumPrice:
                        double.tryParse(minPriceController.text) ?? 0.0,
                    maximumPrice:
                        double.tryParse(maxPriceController.text) ?? 0.0,
                    issueSize: double.tryParse(issueSizeController.text) ?? 0.0,
                    gmpValue: double.tryParse(gmpController.text),
                    biddingStartDate: biddingStart,
                    biddingEndDate: biddingEnd,
                    listingDate: listingDate,
                    featured: featured,
                    isGoodIpo: isGoodIpo,
                    source: 'admin',
                  );
                  await service.saveIpoToFirestore(newItem);
                  if (isGoodIpo) {
                    await service.saveGoodIpoToFirestore(newItem);
                  }
                }

                if (context.mounted) Navigator.pop(context);
                _loadIpos();
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.neonBlue),
              child: const Text('Save / Apply Override'),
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
        content: Text(
            'Remove ${ipo.name} from management? (Curated Good status will be preserved)',
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await ref
                  .read(marketDataServiceProvider)
                  .deleteGoodIpoFromFirestore(ipo.id);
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
