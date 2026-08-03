import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';
import '../../core/services/notification_service.dart';
import 'trustbox_provider.dart';
import '../../core/models/trust_box_item.dart';

class TrustBoxScreen extends ConsumerStatefulWidget {
  const TrustBoxScreen({super.key});

  @override
  ConsumerState<TrustBoxScreen> createState() => _TrustBoxScreenState();
}

class _TrustBoxScreenState extends ConsumerState<TrustBoxScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  final ImagePicker _picker = ImagePicker();

  void _showUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Select Type', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Verified Profit',
                  style: TextStyle(color: Colors.white)),
              leading: const Icon(Icons.trending_up, color: Colors.green),
              onTap: () {
                Navigator.pop(context);
                _showAmountDialog(context, 'Profit');
              },
            ),
            ListTile(
              title: const Text('Verified Loss',
                  style: TextStyle(color: Colors.white)),
              leading: const Icon(Icons.trending_down, color: AppColors.red),
              onTap: () {
                Navigator.pop(context);
                _showAmountDialog(context, 'Loss');
              },
            ),
            ListTile(
              title: const Text('Share Image',
                  style: TextStyle(color: Colors.white)),
              leading: const Icon(Icons.image, color: Colors.blue),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload('', ''); // Regular image share
              },
            ),
            const Divider(color: Colors.white10),
            ListTile(
              title: const Text('Migrate Legacy Data',
                  style: TextStyle(color: Colors.white)),
              leading: const Icon(Icons.move_to_inbox, color: Colors.orange),
              onTap: () {
                Navigator.pop(context);
                _showMigrationConfirmDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMigrationConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Confirm Migration',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'This will copy all legacy data from Realtime Database (SpecialTipsChat) to the current Firestore collection. This process might take a moment.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              _performMigration();
            },
            child: const Text('Start Migration'),
          ),
        ],
      ),
    );
  }

  Future<void> _performMigration() async {
    try {
      if (!mounted) return;

      // 1. Check if user is authenticated with Firebase
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in again to perform migration.'),
            backgroundColor: AppColors.red,
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Migration started...')),
      );

      final count = await ApiClient.instance.migrateTrustBoxData();

      if (!mounted) return;

      if (count > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully migrated $count items!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No legacy data found to migrate.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      String errorMessage = e.toString();
      if (errorMessage.contains('Permission denied')) {
        errorMessage = 'Access denied. Please check your admin privileges.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Migration failed: $errorMessage'),
          backgroundColor: AppColors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _showAmountDialog(BuildContext context, String type) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: Text('Enter $type Amount',
            style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'e.g. 2450',
            hintStyle: const TextStyle(color: AppColors.textSecondary),
            prefixText: type == 'Profit' ? '+ ' : '- ',
            prefixStyle: TextStyle(
                color: type == 'Profit' ? Colors.green : AppColors.red),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) return;
              Navigator.pop(context);
              _pickAndUpload(type, controller.text);
            },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUpload(String type, String amount) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 25);
      if (images.isEmpty) return;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Uploading ${images.length} images...')),
      );

      for (var xFile in images) {
        final fileName = 'profit_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageRef =
            FirebaseStorage.instance.ref().child('verified_profits/$fileName');

        // Upload to Storage
        final uploadTask = await storageRef.putData(await xFile.readAsBytes());
        final downloadUrl = await uploadTask.ref.getDownloadURL();

        // Create TrustBox Item
        final id = ApiClient.instance.collection('TrustBox').doc().id;
        String formattedAmount = '';
        String status = 'Shared Image';

        if (type.isNotEmpty) {
          formattedAmount = type == 'Profit' ? '+$amount' : '-$amount';
          status = 'Verified $type';
        }

        final item = {
          'id': id,
          'message': formattedAmount,
          'status': status,
          'date': (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
          'type': 'image',
          'imgUrl': downloadUrl,
          'width': 1080,
          'height': 1920,
        };

        await ApiClient.instance.saveTrustBoxItem(item);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload successful!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trustBoxProvider);
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      floatingActionButton: authState.isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 90),
              child: FloatingActionButton(
                onPressed: () => _showUploadDialog(context),
                backgroundColor: AppColors.neonPurple,
                child:
                    const Icon(Icons.add_photo_alternate, color: Colors.white),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(state),
            _buildFilterTabs(state),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildGrid(state.filteredItems),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(TrustBoxState state) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!_isSearching)
                const Text(
                  'Trust Box',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'MontserratSemiBold',
                  ),
                )
              else
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search items...',
                      hintStyle:
                          const TextStyle(color: AppColors.textSecondary),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _isSearching = false;
                            _searchController.clear();
                            ref
                                .read(trustBoxProvider.notifier)
                                .setSearchQuery('');
                          });
                        },
                      ),
                    ),
                    onChanged: (val) =>
                        ref.read(trustBoxProvider.notifier).setSearchQuery(val),
                  ),
                ),
              if (!_isSearching)
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: () => setState(() => _isSearching = true),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.neonPurple.withOpacity(0.2), Colors.black],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.neonPurple.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Verified Profit (${_getFilterLabel(state.filter)})',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '+ ₹${NumberFormat('#,###').format(state.totalProfit)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Verified by ${state.filteredItems.length} Users',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.6), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.verified_user, color: Colors.green, size: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(TrustBoxState state) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildTab(TrustBoxFilter.all, 'All Time', state.filter),
          _buildTab(TrustBoxFilter.today, 'Today', state.filter),
          _buildTab(TrustBoxFilter.lastMonth, 'Last Month', state.filter),
          _buildTab(TrustBoxFilter.lastYear, 'Last Year', state.filter),
        ],
      ),
    );
  }

  Widget _buildTab(
      TrustBoxFilter filter, String label, TrustBoxFilter current) {
    final isSelected = filter == current;
    return GestureDetector(
      onTap: () => ref.read(trustBoxProvider.notifier).setFilter(filter),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neonPurple : AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? AppColors.neonPurple : Colors.white10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(List<TrustBoxItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildItemCard(items[index]),
    );
  }

  Widget _buildItemCard(TrustBoxItem item) {
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.isAdmin;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: item.type == 'image' && item.imgUrl != null
                    ? Image.network(
                        item.imgUrl!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Center(
                            child:
                                Icon(Icons.broken_image, color: Colors.grey)),
                      )
                    : const Center(
                        child: Icon(Icons.text_snippet,
                            color: AppColors.neonPurple)),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.message,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.status,
                      style: const TextStyle(
                          color: Colors.green,
                          fontSize: 10,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMM, hh:mm a').format(item.dateTime),
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isAdmin)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => _confirmDelete(context, item),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child:
                      const Icon(Icons.delete, color: AppColors.red, size: 18),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, TrustBoxItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Delete Item', style: TextStyle(color: Colors.white)),
        content: const Text(
            'Are you sure you want to delete this item? This will also remove the image from storage.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Deleting item...')),
                );
                await ApiClient.instance
                    .deleteTrustBoxItem(item.id, item.imgUrl);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Deleted successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Delete failed: $e')),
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

  String _getFilterLabel(TrustBoxFilter filter) {
    switch (filter) {
      case TrustBoxFilter.all:
        return 'All Time';
      case TrustBoxFilter.today:
        return 'Today';
      case TrustBoxFilter.lastMonth:
        return 'Last Month';
      case TrustBoxFilter.lastYear:
        return 'Last Year';
    }
  }
}
