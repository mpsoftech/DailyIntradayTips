import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/env_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';
import '../../core/models/trust_box_item.dart';
import '../../core/providers/notification_providers.dart';
import '../../core/widgets/banner_ad_widget.dart';
import '../profile/profile_provider.dart';

// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class NiftyTipsScreen extends ConsumerStatefulWidget {
  const NiftyTipsScreen({super.key});

  @override
  ConsumerState<NiftyTipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<NiftyTipsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  String? _editingItemId;

  @override
  void initState() {
    super.initState();
    // Reset unread count when screen is opened
    Future.delayed(Duration.zero, () {
      ref.read(unreadNiftyTipsCountProvider.notifier).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.isAdmin;
    final userAsync = ref.watch(userProvider);
    final isPremium = userAsync.value?.isPremium ?? false;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgDarkCard,
        elevation: 1,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.white),
        //   onPressed: () => Navigator.pop(context),
        // ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('F&O Tips',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            Text('Broadcast Channel',
                style: TextStyle(
                    color: AppColors.neonGold.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white70),
            onPressed: () {},
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: FloatingActionButton(
                onPressed: () async {
                  const message =
                      'Hello Support, I have a question regarding Nifty Tips.';
                  final whatsappUrl =
                      'https://wa.me/${EnvConfig.primaryWhatsAppNumber}?text=${Uri.encodeComponent(message)}';
                  if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                    await launchUrl(Uri.parse(whatsappUrl),
                        mode: LaunchMode.externalApplication);
                  }
                },
                backgroundColor: const Color(0xFF25D366),
                child: const FaIcon(FontAwesomeIcons.whatsapp,
                    color: Colors.white),
              ),
            ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ApiClient.instance.getSpecialTipsReviewStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            color: Colors.white10, size: 64),
                        SizedBox(height: 16),
                        Text('No messages yet',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }

                final items = snapshot.data!
                    .map((e) => TrustBoxItem.fromJson(e))
                    .toList();

                return _buildChatList(items, isAdmin);
              },
            ),
          ),
          if (!isPremium) ...[
            const BannerAdWidget(),
            const SizedBox(height: 8),
          ],
          _buildAdminInput(isAdmin),
        ],
      ),
    );
  }

  Widget _buildChatList(List<TrustBoxItem> items, bool isAdmin) {
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final nextItem = (index + 1 < items.length) ? items[index + 1] : null;

        final showDateDivider = _shouldShowDateDivider(nextItem, item);

        return Column(
          children: [
            if (showDateDivider) _buildDateDivider(item.dateTime),
            _buildChatBubble(item, isAdmin),
          ],
        );
      },
    );
  }

  bool _shouldShowDateDivider(
      TrustBoxItem? olderItem, TrustBoxItem currentItem) {
    if (olderItem == null) return true;
    final olderDate = olderItem.dateTime;
    final currentDate = currentItem.dateTime;
    return olderDate.year != currentDate.year ||
        olderDate.month != currentDate.month ||
        olderDate.day != currentDate.day;
  }

  Widget _buildDateDivider(DateTime dateTime) {
    String dateStr;
    final now = DateTime.now();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));

    if (dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day) {
      dateStr = 'Today';
    } else if (dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day) {
      dateStr = 'Yesterday';
    } else {
      dateStr = DateFormat('MMMM dd, yyyy').format(dateTime);
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 24),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2C34),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 1,
              offset: const Offset(0, 1),
            )
          ],
        ),
        child: Text(
          dateStr,
          style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildChatBubble(TrustBoxItem item, bool isAdmin) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
              decoration: const BoxDecoration(
                color: Color(0xFF1F2C34),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                  bottomLeft: Radius.circular(0),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.type == 'image' && item.imgUrl != null)
                    GestureDetector(
                      onTap: () => _viewImage(item.imgUrl!),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            item.imgUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 200,
                                width: double.infinity,
                                color: Colors.white.withValues(alpha: 0.05),
                                child: const Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2)),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              height: 100,
                              color: Colors.white.withValues(alpha: 0.05),
                              child: const Center(
                                  child: Icon(Icons.broken_image,
                                      color: Colors.grey)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Wrap(
                    alignment: WrapAlignment.start,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    runSpacing: 4,
                    spacing: 12,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Linkify(
                          onOpen: (link) async {
                            final uri = Uri.tryParse(link.url);
                            if (uri != null && await canLaunchUrl(uri)) {
                              await launchUrl(uri,
                                  mode: LaunchMode.externalApplication);
                            }
                          },
                          text: item.message,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14.5, height: 1.3),
                          linkStyle: const TextStyle(color: Colors.blue),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat('hh:mm a').format(item.dateTime),
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 10),
                            ),
                            if (isAdmin) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _editingItemId = item.id;
                                    _messageController.text = item.message;
                                  });
                                },
                                child: const Icon(Icons.edit_outlined,
                                    color: Colors.blue, size: 14),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _confirmDelete(item),
                                child: const Icon(Icons.delete_outline,
                                    color: AppColors.red, size: 14),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 48), // Padding on the right
        ],
      ),
    );
  }

  Widget _buildAdminInput(bool isAdmin) {
    if (!isAdmin) return const SizedBox.shrink();

    final isEditing = _editingItemId != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: const BoxDecoration(
        color: Colors
            .transparent, // Transparent background for the outer container
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEditing)
              Container(
                margin: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.edit_note, color: Colors.blue, size: 18),
                    const SizedBox(width: 8),
                    const Text('Editing message',
                        style: TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _editingItemId = null;
                          _messageController.clear();
                        });
                      },
                      child:
                          const Icon(Icons.close, color: Colors.blue, size: 16),
                    ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F2C34),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_a_photo_outlined,
                              color: Colors.white60, size: 22),
                          onPressed: () => _pickAndUploadImages(
                              _messageController.text.trim()),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16),
                            maxLines: 5,
                            minLines: 1,
                            decoration: InputDecoration(
                              hintText:
                                  isEditing ? 'Edit message...' : 'Message',
                              hintStyle: const TextStyle(
                                  color: Colors.white30, fontSize: 16),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendTextMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isEditing ? Colors.blue : const Color(0xFF00A884),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(isEditing ? Icons.check : Icons.send,
                        color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _viewImage(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: Image.network(url),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendTextMessage() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) return;

    if (_editingItemId != null) {
      try {
        final id = _editingItemId!;
        final collection = ApiClient.instance.collection('NiftyTips');
        final doc = await collection.doc(id).get();
        if (doc.exists) {
          final data = Map<String, dynamic>.from(doc.data() as Map);
          data['message'] = msg;
          data['status'] = 'Admin Update (Edited)';

          await ApiClient.instance.saveSpecialTipsReviewItem(data);
        }

        setState(() {
          _editingItemId = null;
          _messageController.clear();
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Update failed: $e')),
          );
        }
      }
      return;
    }

    final id = ApiClient.instance.collection('NiftyTips').doc().id;
    final item = {
      'id': id,
      'message': msg,
      'date': (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
      'type': 'text',
      'status': 'Admin Update',
    };

    try {
      await ApiClient.instance.saveSpecialTipsReviewItem(item);

      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Send failed: $e')),
        );
      }
    }
  }

  Future<void> _pickAndUploadImages(String message) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 25);
      if (images.isEmpty) return;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploading ${images.length} images...')),
        );
      }

      for (var xFile in images) {
        final fileName = 'special_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageRef =
            FirebaseStorage.instance.ref().child('special_reviews/$fileName');

        final uploadTask = await storageRef.putData(await xFile.readAsBytes());
        final downloadUrl = await uploadTask.ref.getDownloadURL();

        final id = ApiClient.instance.collection('NiftyTips').doc().id;
        final item = {
          'id': id,
          'message': message,
          'date': (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
          'type': 'image',
          'imgUrl': downloadUrl,
          'status': 'Admin Share',
        };

        await ApiClient.instance.saveSpecialTipsReviewItem(item);
      }
      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    }
  }

  void _scrollToBottom() {
    // With reverse: true, the bottom is offset 0.
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _confirmDelete(TrustBoxItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Delete Tip', style: TextStyle(color: Colors.white)),
        content: const Text('Delete this special tip permanently?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiClient.instance
                  .deleteSpecialTipsReviewItem(item.id, item.imgUrl);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(
    const PreviewWrapper(
      child: NiftyTipsScreen(),
    ),
  );
}
