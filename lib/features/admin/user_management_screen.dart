import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/user_model.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('User Management',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ApiClient.instance.getUsersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red)));
                }

                final allUsers =
                    snapshot.data!.map((e) => UserModel.fromJson(e)).toList();

                final totalUsers = allUsers.length;
                final activeTodayCount =
                    allUsers.where((u) => _isActiveToday(u.lastActive)).length;

                final filteredUsers = allUsers.where((user) {
                  final query = _searchQuery.toLowerCase();
                  final isNameMatch = user.name.toLowerCase().contains(query);
                  final isPhoneMatch = user.phone.contains(query);
                  final isUidMatch = user.uid.toLowerCase().contains(query);
                  final isActiveMatch =
                      query == 'active' && _isActiveToday(user.lastActive);

                  return isNameMatch ||
                      isPhoneMatch ||
                      isUidMatch ||
                      isActiveMatch;
                }).toList();

                return Column(
                  children: [
                    _buildStatsHeader(totalUsers, activeTodayCount),
                    Expanded(
                      child: filteredUsers.isEmpty
                          ? const Center(
                              child: Text('No users found',
                                  style: TextStyle(
                                      color: AppColors.textSecondary)))
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredUsers.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) =>
                                  _buildUserCard(filteredUsers[index]),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search by name, phone or UID...',
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon: const Icon(Icons.search, color: AppColors.neonBlue),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white70),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.bgDarkCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    final bool isPremium = user.isPremium;
    final bool isActive = _isActiveToday(user.lastActive);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? AppColors.neonGreen.withValues(alpha: 0.3)
              : isPremium
                  ? AppColors.neonGold.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    backgroundColor: isPremium
                        ? AppColors.neonGold.withValues(alpha: 0.1)
                        : Colors.white.withValues(alpha: 0.05),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: TextStyle(
                          color: isPremium ? AppColors.neonGold : Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (isActive)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.neonGreen,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.bgDarkCard, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(user.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        if (isActive) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.neonGreen.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('ACTIVE',
                                style: TextStyle(
                                    color: AppColors.neonGreen,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(user.phone,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              _buildPlanBadge(user.plan, user.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat('Coins', '${user.coins}', Icons.monetization_on,
                  Colors.amber),
              _buildStat('Accuracy', user.accuracy, Icons.track_changes,
                  AppColors.neonGreen),
              _buildStat('Picks', '${user.picksFollowed}',
                  Icons.trending_up_rounded, AppColors.neonBlue),
            ],
          ),
          if (user.expiryDate != null || user.lastActive != null) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (user.expiryDate != null)
                  Row(
                    children: [
                      const Icon(Icons.event_available,
                          color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'Exp: ${DateFormat('MMM dd').format(user.expiryDate!)}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                if (user.lastActive != null)
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'Active: ${_formatLastActive(user.lastActive!)}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showEditUserDialog(user),
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.neonBlue,
                    side: const BorderSide(color: AppColors.neonBlue),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.whatsapp,
                  size: 24,
                  color: Color(0xFF25D366),
                ),
                onPressed: () async {
                  final cleanPhone = user.phone.replaceAll(RegExp(r'\D'), '');

                  final whatsappNumber = cleanPhone.startsWith('91')
                      ? cleanPhone
                      : '91$cleanPhone';

                  final whatsappUrl =
                      Uri.parse('https://wa.me/$whatsappNumber');

                  try {
                    final canLaunch = await canLaunchUrl(whatsappUrl);

                    if (!mounted) return;

                    if (canLaunch) {
                      await launchUrl(
                        whatsappUrl,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not launch WhatsApp'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not launch WhatsApp'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => _confirmDeleteUser(user),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.red, size: 20),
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

  Widget _buildPlanBadge(String plan, String status) {
    Color color;
    switch (plan.toLowerCase()) {
      case 'platinum':
        color = Colors.cyanAccent;
        break;
      case 'gold':
      case 'premium':
        color = AppColors.neonGold;
        break;
      default:
        color = Colors.grey;
    }

    if (status.toLowerCase() == 'admin') {
      color = AppColors.neonPurple;
      plan = 'ADMIN';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        plan.toUpperCase(),
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 10)),
          ],
        ),
      ],
    );
  }

  void _showEditUserDialog(UserModel user) {
    final TextEditingController nameController =
        TextEditingController(text: user.name);
    final TextEditingController coinsController =
        TextEditingController(text: user.coins.toString());
    String selectedPlan = user.plan.toLowerCase();
    String selectedStatus = user.status.toLowerCase();
    DateTime? selectedExpiry = user.expiryDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgDarkCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Edit User', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Full Name'),
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('Enter name'),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Plan Type'),
                _buildDropdown(
                  ['free', 'gold', 'platinum', 'premium'],
                  selectedPlan,
                  (val) => setDialogState(() => selectedPlan = val!),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('User Status'),
                _buildDropdown(
                  ['user', 'premium', 'admin'],
                  selectedStatus,
                  (val) => setDialogState(() => selectedStatus = val!),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Coins Balance'),
                TextField(
                  controller: coinsController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Enter coins'),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Membership Expiry'),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedExpiry ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedExpiry = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: AppColors.neonGold, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          selectedExpiry != null
                              ? DateFormat('MMM dd, yyyy')
                                  .format(selectedExpiry!)
                              : 'No expiry set',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedUser = user.toJson();
                updatedUser['name'] = nameController.text;
                updatedUser['coins'] = int.tryParse(coinsController.text) ?? 0;
                updatedUser['plan'] = selectedPlan;
                updatedUser['status'] = selectedStatus;
                updatedUser['expiryDate'] = selectedExpiry != null
                    ? Timestamp.fromDate(selectedExpiry!)
                    : null;

                try {
                  await ApiClient.instance.updateUser(updatedUser);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Update failed: $e')));
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildDropdown(
      List<String> options, String current, Function(String?) onChanged) {
    // Ensure current value exists in options to prevent crash
    final String safeValue =
        options.contains(current) ? current : options.first;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          dropdownColor: AppColors.bgDarkCard,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
          isExpanded: true,
          style: const TextStyle(color: Colors.white),
          items: options
              .map((e) => DropdownMenuItem(
                  value: e, child: Text(e[0].toUpperCase() + e.substring(1))))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildStatsHeader(int total, int active) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildStatCard('Total Users', '$total', Icons.people_outline,
              AppColors.neonBlue),
          const SizedBox(width: 12),
          _buildStatCard('Active Today', '$active', Icons.bolt_rounded,
              AppColors.neonGreen),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isActiveToday(DateTime? lastActive) {
    if (lastActive == null) return false;
    final now = DateTime.now();
    return lastActive.year == now.year &&
        lastActive.month == now.month &&
        lastActive.day == now.day;
  }

  String _formatLastActive(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(dateTime);
    }
  }

  void _confirmDeleteUser(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Delete User', style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete ${user.name}?',
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                await ApiClient.instance.deleteUser(user.uid);
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Delete failed: $e')));
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }
}
