import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dit_flutter/core/config/env_config.dart';
import 'package:dit_flutter/core/network/razorpay_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';
import 'membership_provider.dart';

class PaymentDialog extends ConsumerStatefulWidget {
  final String planName;
  final String price;

  const PaymentDialog({super.key, required this.planName, required this.price});

  static void show(BuildContext context, String planName, String price) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentDialog(planName: planName, price: price),
    );
  }

  @override
  ConsumerState<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends ConsumerState<PaymentDialog> {
  bool _isLoading = false;
  late RazorpayService _razorpayService;

  @override
  void initState() {
    super.initState();
    _razorpayService = RazorpayService(
      onSuccess: _handlePaymentSuccess,
      onFailure: _handlePaymentError,
    );
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    setState(() => _isLoading = true);

    final user = ref.read(userProvider).value;
    if (user == null) return;

    try {
      final String plan = widget.planName.toLowerCase();
      final int days = plan == 'gold' ? 30 : 90;
      final expiryDate = DateTime.now().add(Duration(days: days));

      // 1. Update User Profile
      await ApiClient.instance.updateUser({
        'uid': user.uid,
        'status': 'premium',
        'plan': plan,
        'expiryDate': Timestamp.fromDate(expiryDate),
      });

      // 2. Save Transaction Record
      await ApiClient.instance
          .collection('Payments')
          .doc(response.paymentId)
          .set({
        'userId': user.uid,
        'userName': user.name,
        'plan': plan,
        'amount': widget.price,
        'paymentId': response.paymentId,
        'orderId': response.orderId,
        'status': 'completed',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Sync with Subscriptions collection (for UI)
      await ApiClient.instance.collection('Subscriptions').doc(user.uid).set({
        'userId': user.uid,
        'planName': plan,
        'status': 'active',
        'currentEnd': Timestamp.fromDate(expiryDate),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment Successful! Premium access unlocked.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating database: $e')),
        );
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment Failed: ${response.message}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _startPayment() async {
    final user = ref.read(userProvider).value;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please login to continue')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final plan = widget.planName.toLowerCase();
      final int amountInPaise = plan == 'gold' ? 99900 : 210000;

      _razorpayService.openCheckout(
        key: EnvConfig.razorpayKeyId,
        amount: amountInPaise,
        name: 'Daily Intraday Tips',
        description: '${widget.planName} Plan Purchase',
        email: user.phone.isNotEmpty ? '${user.phone}@dit.com' : 'user@dit.com',
        contact: user.phone,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subscribe to ${widget.planName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Plan Details
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.neonPurple.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  widget.price,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'One-time payment via Razorpay',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          // Action Button
          ElevatedButton(
            onPressed: _isLoading ? null : _startPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonPurple,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'Proceed to Payment',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            'Secure payment processed by Razorpay',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
