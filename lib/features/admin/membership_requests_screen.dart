import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import '../../core/network/api_client.dart';
import '../../core/models/membership_request.dart';
import '../../core/theme/app_colors.dart';

class MembershipRequestsScreen extends StatelessWidget {
  const MembershipRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: StreamBuilder<QuerySnapshot>(
        stream: ApiClient.instance
            .collection('MembershipRequests')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          final int count = snapshot.hasData ? snapshot.data!.docs.length : 0;

          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Membership Requests',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(
                    'Total: $count',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.neonGold),
                  onPressed: () {
                    (context as Element).markNeedsBuild();
                  },
                ),
              ],
            ),
            body: _buildBody(context, snapshot),
          );
        },
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Firestore Error: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => (context as Element).markNeedsBuild(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonGold,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Retry'),
              ),
              const SizedBox(height: 8),
              const Text(
                'If this is a "FAILED_PRECONDITION" error, you need to create a Firestore index for MembershipRequests.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    final requests = snapshot.data!.docs
        .map((doc) => MembershipRequest.fromFirestore(doc))
        .toList();

    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                color: AppColors.textMuted.withOpacity(0.5), size: 64),
            const SizedBox(height: 16),
            const Text('No membership requests found',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final request = requests[index];
        return _buildRequestCard(context, request);
      },
    );
  }

  Widget _buildRequestCard(BuildContext context, MembershipRequest request) {
    final isPending = request.status == 'pending';
    final dateStr = DateFormat('MMM dd, hh:mm a').format(request.timestamp);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isPending
              ? AppColors.neonGold.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                request.planName,
                style: const TextStyle(
                  color: AppColors.neonGold,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                request.status.toUpperCase(),
                style: TextStyle(
                  color: _getStatusColor(request.status),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            request.userName,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            request.phone,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          if (request.paymentScreenshot != null &&
              request.paymentScreenshot!.isNotEmpty) ...[
            const SizedBox(height: 16),
            if (request.paymentScreenshot == 'razorpay_verified')
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.neonBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.neonBlue.withValues(alpha: 0.3)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_user_rounded,
                        color: AppColors.neonBlue, size: 32),
                    const SizedBox(height: 8),
                    const Text(
                      'Payment Verified by Razorpay',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                    Text(
                      'Ref: ${request.id.replaceFirst('auto_', '')}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11),
                    ),
                  ],
                ),
              )
            else
              GestureDetector(
                onTap: () =>
                    _showFullImage(context, request.paymentScreenshot!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: request.paymentScreenshot!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 150,
                      color: Colors.white.withOpacity(0.05),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 150,
                      color: Colors.white.withOpacity(0.05),
                      child: const Icon(Icons.error, color: Colors.red),
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                request.price,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                dateStr,
                style:
                    const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          if (request.status == 'approved' && request.expiryDate != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.neonGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.neonGreen.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_available,
                      color: AppColors.neonGreen, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Expires: ${DateFormat('MMM dd, yyyy').format(request.expiryDate!)}',
                    style: const TextStyle(
                        color: AppColors.neonGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 20),
            const Divider(color: Colors.white10),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        _handleAction(context, request, 'rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        _handleAction(context, request, 'approved'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neonGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.neonGreen;
      case 'rejected':
        return AppColors.red;
      default:
        return AppColors.neonGold;
    }
  }

  Future<void> _handleAction(
      BuildContext context, MembershipRequest request, String action) async {
    try {
      debugPrint('Handling action $action for request ${request.id}');
      final batch = ApiClient.instance.firestore.batch();

      // 1. Update request status
      final requestRef =
          ApiClient.instance.collection('MembershipRequests').doc(request.id);
      batch.update(requestRef, {'status': action});

      // 2. If approved, update user plan and request record
      if (action == 'approved') {
        final now = DateTime.now();
        final bool isPlatinum = request.planName.toUpperCase() == 'PLATINUM';
        final expiry =
            DateTime(now.year, now.month + (isPlatinum ? 3 : 1), now.day);

        // Update the request record itself with the expiry date
        batch.update(requestRef, {'expiryDate': Timestamp.fromDate(expiry)});

        final userRef = ApiClient.instance.collection('Users').doc(request.uid);
        debugPrint(
            'Updating user ${request.uid} to premium plan ${request.planName}');
        batch.update(userRef, {
          'plan': request.planName.toLowerCase(),
          'status': 'premium',
          'expiryDate': Timestamp.fromDate(expiry),
        });
      }

      await batch.commit();
      debugPrint(
          'Successfully committed action $action for request ${request.id}');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request $action successfully')),
        );
      }
    } catch (e) {
      debugPrint('Error in _handleAction: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    if (imageUrl.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: PhotoView(
            imageProvider: CachedNetworkImageProvider(imageUrl),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 2,
          ),
        ),
      ),
    );
  }
}
