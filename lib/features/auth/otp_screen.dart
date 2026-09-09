import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/env_config.dart';
import '../../core/network/api_client.dart';
import '../../core/router/auth_state.dart';
import '../../core/theme/app_colors.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';

/// Updated OtpScreen to match the provided UI design and handle real Firebase Auth.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.name,
    required this.verificationId,
  });

  final String phoneNumber;
  final String name;
  final String verificationId;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  bool _loading = false;

  Future<void> _verify(String code) async {
    if (code.length < 6) return;

    setState(() => _loading = true);

    try {
      // 1. Create Credential
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: code,
      );

      // 2. Sign in with Firebase
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        // 3. Save/Update User in Firestore
        final userDoc = ApiClient.instance.collection('Users').doc(user.uid);
        final docSnapshot = await userDoc.get();
        final userData = docSnapshot.data() as Map<String, dynamic>?;
        final isAdmin = EnvConfig.adminNumbers.contains(widget.phoneNumber);

        if (!docSnapshot.exists ||
            userData == null ||
            userData['name'] == null) {
          // First time login OR fixing a corrupted "phantom" document
          await userDoc.set({
            'uid': user.uid,
            'name': widget.name,
            'phone': widget.phoneNumber,
            'createdAt': userData?['createdAt'] ?? FieldValue.serverTimestamp(),
            'lastLogin': FieldValue.serverTimestamp(),
            'status': isAdmin ? 'admin' : (userData?['status'] ?? 'user'),
            'plan': isAdmin ? 'premium' : (userData?['plan'] ?? 'free'),
            'coins': userData?['coins'] ?? 0,
            'accuracy': userData?['accuracy'] ?? '95%',
            'picksFollowed': userData?['picksFollowed'] ?? 0,
          }, SetOptions(merge: true));
        } else {
          // Returning user with healthy profile - Update last login and ensure admin status
          final Map<String, dynamic> updates = {
            'lastLogin': FieldValue.serverTimestamp(),
            'uid': user.uid, // Keep UID updated
          };

          if (isAdmin) {
            updates['status'] = 'admin';
            updates['plan'] = 'premium';
          }

          await userDoc.update(updates);
        }

        // 4. Update local app state
        await ref.read(authControllerProvider.notifier).login(isAdmin: isAdmin);

        if (!mounted) return;
        context.go('/home');
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid OTP or error: ${e.toString()}')),
      );
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Custom Pin Theme for Pinput
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24), // Circular/Oval style
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.neonPurple, width: 1.5),
        color: Colors.white.withOpacity(0.1),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Stack(
          children: [
            // Background Glow Effect
            Positioned(
              top: -100,
              left: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.neonPurple.withOpacity(0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Main Content
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),

                  // App Logo
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: const Image(
                        image: AssetImage('assets/images/ic_round_logo.png'),
                        width: 60,
                        height: 60,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Title & Subtitle
                  const Text(
                    'Verify Access',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'MontserratSemiBold',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Please enter the verification code We just send to ${widget.phoneNumber}.',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Form Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgDarkCard.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                    child: Column(
                      children: [
                        // OTP Input
                        Pinput(
                          length: 6,
                          controller: _otpController,
                          defaultPinTheme: defaultPinTheme,
                          focusedPinTheme: focusedPinTheme,
                          onCompleted: _loading ? null : _verify,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        ),

                        const SizedBox(height: 32),

                        // Verify Button
                        InkWell(
                          onTap: _loading
                              ? null
                              : () => _verify(_otpController.text),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.neonPurple,
                                  AppColors.neonBlue
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.neonPurple.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: _loading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Verify',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Resend OTP
                        TextButton(
                          onPressed: _loading
                              ? null
                              : () {
                                  // TODO: Add resend logic
                                },
                          child: Text(
                            'Resend otp',
                            style: TextStyle(
                              color: Colors.blue.shade400,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Get Support Button
                        Container(
                          width: double.infinity,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton(
                            onPressed: () async {
                              const message =
                                  'Hello Support, I am facing an issue with logging into the DIT app.';
                              final whatsappUrl =
                                  'https://wa.me/${EnvConfig.primaryWhatsAppNumber}?text=${Uri.encodeComponent(message)}';
                              if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                                await launchUrl(Uri.parse(whatsappUrl),
                                    mode: LaunchMode.externalApplication);
                              }
                            },
                            child: Text(
                              'Get Support',
                              style: TextStyle(
                                color: Colors.blue.shade400,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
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
    const PreviewWrapper(
      child: OtpScreen(
        phoneNumber: '+919876543210',
        name: 'John Doe',
        verificationId: 'mock_id',
      ),
    ),
  );
}
