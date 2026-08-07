import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dit_flutter/core/config/env_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';
import 'membership_provider.dart';

class PaymentDialog extends ConsumerStatefulWidget {
  final String planName;
  final String price;

  const PaymentDialog({
    super.key,
    required this.planName,
    required this.price,
  });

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
  File? _image;
  bool _isSubmitting = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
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

    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select payment screenshot')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      debugPrint('Uploading screenshot for user: ${user.uid}');
      String? imageUrl;

      // Upload to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('MembershipRequests')
          .child('${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg');

      await storageRef.putFile(_image!);
      imageUrl = await storageRef.getDownloadURL();

      debugPrint('Submitting membership request for user: ${user.uid}');
      await ApiClient.instance.collection('MembershipRequests').add({
        'uid': user.uid,
        'userName': user.name,
        'phone': user.phone,
        'planName': widget.planName,
        'price': widget.price,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
        'imageUrl': imageUrl,
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Request submitted! Opening WhatsApp...')),
        );

        // Redirect to WhatsApp
        final message =
            'Hello Admin, I have just paid ${widget.price} for the ${widget.planName} plan and uploaded the screenshot in the app. Please approve my request. (User ID: ${user.uid})';
        final whatsappUrl =
            'https://wa.me/${EnvConfig.primaryWhatsAppNumber}?text=${Uri.encodeComponent(message)}';

        if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
          await launchUrl(Uri.parse(whatsappUrl),
              mode: LaunchMode.externalApplication);
        } else {
          debugPrint('Could not launch WhatsApp URL: $whatsappUrl');
        }
      }
    } catch (e) {
      debugPrint('Error submitting membership request: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingRequest = ref.watch(pendingMembershipRequestProvider);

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
                Expanded(
                  child: Text(
                    pendingRequest.value != null
                        ? 'Request Status'
                        : 'Pay for ${widget.planName} Plan (${widget.price})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close,
                        color: Colors.white70, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            pendingRequest.when(
              data: (request) {
                if (request == null) return _buildPaymentForm(context);
                return _buildPendingStatus(context, request);
              },
              loading: () => const Center(
                  child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: AppColors.neonPurple),
              )),
              error: (err, _) => _buildPaymentForm(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingStatus(BuildContext context, request) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.neonGold.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.history_rounded,
              color: AppColors.neonGold, size: 40),
        ),
        const SizedBox(height: 24),
        const Text(
          'Request Already Sent',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Your membership request for the ${request.planName} plan has been sent and is currently being processed by our team.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Divider(color: Colors.white10),
        const SizedBox(height: 32),
        const Text(
          'Have questions?',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () async {
            final message =
                'Hello Support, I have a question regarding my pending membership request for the ${request.planName} plan.';
            final whatsappUrl =
                'https://wa.me/${EnvConfig.primaryWhatsAppNumber}?text=${Uri.encodeComponent(message)}';

            if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
              await launchUrl(Uri.parse(whatsappUrl),
                  mode: LaunchMode.externalApplication);
            }
          },
          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
          label: const Text('Contact Support on WhatsApp'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.neonGreen.withValues(alpha: 0.1),
            foregroundColor: AppColors.neonGreen,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.neonGreen, width: 1.5),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentForm(BuildContext context) {
    return Column(
      children: [
        // QR Code Image Placeholder
        Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/payment_qr.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.qr_code_2,
                size: 100,
                color: Colors.white24,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // UPI ID Section
        const Text(
          'OR Pay via UPI ID',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'dit.patel@fam',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(const ClipboardData(text: 'dit.patel@fam'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('UPI ID copied to clipboard!'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                child: const Icon(Icons.copy_rounded,
                    color: AppColors.neonPurple, size: 20),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () async {
                  final am = widget.price.replaceAll('₹', '').trim();
                  final url = 'upi://pay?pa=dit.patel@fam&pn=DIT&am=$am&cu=INR';
                  if (await canLaunchUrl(Uri.parse(url))) {
                    await launchUrl(Uri.parse(url),
                        mode: LaunchMode.externalApplication);
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('No UPI app found on device')),
                      );
                    }
                  }
                },
                child: const Icon(Icons.open_in_new_rounded,
                    color: AppColors.neonBlue, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Image Picker Section
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _image != null
                    ? AppColors.neonGreen
                    : Colors.white.withOpacity(0.1),
                style: BorderStyle.solid,
              ),
            ),
            child: _image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(_image!, fit: BoxFit.cover),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          color: AppColors.neonGold, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'Tap to add payment screenshot',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 32),

        // Action Button
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitRequest,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.neonBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : const Text(
                  'Send Payment Screenshot',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }
}
