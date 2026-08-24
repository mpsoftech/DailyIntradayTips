import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/env_config.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';

// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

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
  XFile? _receiptImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (image != null) {
      setState(() => _receiptImage = image);
    }
  }

  Future<void> _launchPaymentLink() async {
    final user = ref.read(userProvider).value;
    final phone = user?.phone ?? '';
    final name = user?.name ?? 'Guest';

    // Append prefill parameters to Razorpay link
    // Standard Payment Page params: ?contact=PHONE&email=EMAIL
    final Uri originalUri = Uri.parse(EnvConfig.goldPlanPaymentLink);
    final String cleanPhone = phone.replaceAll(RegExp(r'\D'), '');

    final Map<String, String> params = {
      'contact': cleanPhone,
      'email': phone.isNotEmpty ? '$cleanPhone@dit.com' : 'user@dit.com',
      'name': name,
    };

    final Uri uri = originalUri.replace(
      queryParameters: {...originalUri.queryParameters, ...params},
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch payment link')),
        );
      }
    }
  }

  Future<void> _submitRequest() async {
    final user = ref.read(userProvider).value;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to continue')),
      );
      return;
    }

    if (_receiptImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please upload your payment receipt screenshot')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Upload Image to Storage
      final fileName =
          'receipt_${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storageRef =
          FirebaseStorage.instance.ref().child('membership_requests/$fileName');

      final uploadTask = await storageRef.putFile(File(_receiptImage!.path));
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // 2. Create Membership Request in Firestore
      final requestId =
          ApiClient.instance.collection('MembershipRequests').doc().id;
      final requestData = {
        'id': requestId,
        'uid': user.uid,
        'userName': user.name,
        'phone': user.phone,
        'planName': widget.planName,
        'price': widget.price,
        'status': 'pending',
        'imageUrl': downloadUrl,
        'timestamp': FieldValue.serverTimestamp(),
      };

      await ApiClient.instance
          .collection('MembershipRequests')
          .doc(requestId)
          .set(requestData);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Request submitted! Admin will verify and activate your plan shortly.'),
            backgroundColor: AppColors.neonPurple,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pay for ${widget.planName}',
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
            const SizedBox(height: 14),

            if (widget.planName.toUpperCase() == 'GOLD') ...[
              ElevatedButton.icon(
                onPressed: _launchPaymentLink,
                icon: const Icon(Icons.link),
                label: const Text('Pay via Razorpay Link'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Expanded(child: Divider(color: Colors.white10)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OR',
                        style: TextStyle(color: Colors.white24, fontSize: 12)),
                  ),
                  Expanded(child: Divider(color: Colors.white10)),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // QR Code Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/payment_qr.jpeg',
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Scan QR to Pay via UPI',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'Payable Amount: ${widget.price}',
                    style: const TextStyle(
                      color: AppColors.neonPurple,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Instructions
            const Text(
              '1. Scan QR and complete payment\n2. Take a screenshot of the receipt\n3. Upload the screenshot below',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),

            // Upload Button / Preview
            GestureDetector(
              onTap: _isLoading ? null : _pickImage,
              child: Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _receiptImage != null
                        ? AppColors.neonPurple
                        : Colors.white.withOpacity(0.1),
                    style: _receiptImage != null
                        ? BorderStyle.solid
                        : BorderStyle.none,
                  ),
                ),
                child: _receiptImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(
                          File(_receiptImage!.path),
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            color: Colors.white.withOpacity(0.4),
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Upload Payment Receipt',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 14),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _submitRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Submit for Verification',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const PaymentDialog(planName: 'Gold', price: '₹999'),
    ),
  );
}
