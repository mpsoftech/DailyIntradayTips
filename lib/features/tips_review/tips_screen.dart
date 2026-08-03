import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';
import '../../core/models/trust_box_item.dart';

class TipsReviewScreen extends ConsumerStatefulWidget {
  const TipsReviewScreen({super.key});

  @override
  ConsumerState<TipsReviewScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsReviewScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  String? _editingItemId;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgDarkCard,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Special Tips',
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
          _buildAdminInput(isAdmin),
        ],
      ),
    );
  }

  Widget _buildChatList(List<TrustBoxItem> items, bool isAdmin) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final prevItem = index > 0 ? items[index - 1] : null;

        final showDateDivider = _shouldShowDateDivider(prevItem, item);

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
      TrustBoxItem? prevItem, TrustBoxItem currentItem) {
    if (prevItem == null) return true;
    final prevDate = prevItem.dateTime;
    final currentDate = currentItem.dateTime;
    return prevDate.year != currentDate.year ||
        prevDate.month != currentDate.month ||
        prevDate.day != currentDate.day;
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Colors.white10)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              dateStr,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const Expanded(child: Divider(color: Colors.white10)),
        ],
      ),
    );
  }

  Widget _buildChatBubble(TrustBoxItem item, bool isAdmin) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Admin Avatar
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.neonPurple.withValues(alpha: 0.1),
              border: Border.all(
                  color: AppColors.neonPurple.withValues(alpha: 0.2)),
            ),
            child: const Center(
              child: Text('DIT',
                  style: TextStyle(
                      color: AppColors.neonPurple,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 8),
          // Bubble Content
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 4),
                  child: Text('Admin',
                      style: TextStyle(
                          color: AppColors.neonPurple,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.type == 'image' && item.imgUrl != null)
                        GestureDetector(
                          onTap: () => _viewImage(item.imgUrl!),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              item.imgUrl!,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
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
                      if (item.message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            item.message,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14, height: 1.4),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat('hh:mm a').format(item.dateTime),
                              style: const TextStyle(
                                  color: Colors.white24, fontSize: 10),
                            ),
                            if (isAdmin) ...[
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _editingItemId = item.id;
                                    _messageController.text = item.message;
                                  });
                                  _scrollToBottom();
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
                ),
              ],
            ),
          ),
          const SizedBox(width: 48), // Padding on the right for other side
        ],
      ),
    );
  }

  Widget _buildAdminInput(bool isAdmin) {
    if (!isAdmin) return const SizedBox.shrink();

    final isEditing = _editingItemId != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEditing)
              Container(
                padding: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
                child: Row(
                  children: [
                    const Icon(Icons.edit, color: Colors.blue, size: 12),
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
                      child: const Icon(Icons.close,
                          color: AppColors.textSecondary, size: 16),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_a_photo_outlined,
                      color: AppColors.neonPurple, size: 24),
                  onPressed: () =>
                      _pickAndUploadImages(_messageController.text.trim()),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      maxLines: 4,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: isEditing
                            ? 'Edit message...'
                            : 'Write a special tip...',
                        hintStyle: const TextStyle(
                            color: Colors.white24, fontSize: 14),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendTextMessage,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: isEditing ? Colors.blue : AppColors.neonPurple,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                (isEditing ? Colors.blue : AppColors.neonPurple)
                                    .withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]),
                    child: Icon(isEditing ? Icons.check : Icons.send,
                        color: Colors.white, size: 20),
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
        final collection = ApiClient.instance.collection('SpecialTipsReview');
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

    final id = ApiClient.instance.collection('SpecialTipsReview').doc().id;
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

        final id = ApiClient.instance.collection('SpecialTipsReview').doc().id;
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
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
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
