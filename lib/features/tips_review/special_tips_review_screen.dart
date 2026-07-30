import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';
import '../../core/services/notification_service.dart';
import '../../core/models/trust_box_item.dart';

class SpecialTipsReviewScreen extends ConsumerStatefulWidget {
  const SpecialTipsReviewScreen({super.key});

  @override
  ConsumerState<SpecialTipsReviewScreen> createState() =>
      _SpecialTipsReviewScreenState();
}

class _SpecialTipsReviewScreenState
    extends ConsumerState<SpecialTipsReviewScreen> {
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
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Special Tips Review',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                    child: Text('No reviews found',
                        style: TextStyle(color: AppColors.textSecondary)),
                  );
                }

                final items = snapshot.data!
                    .map((e) => TrustBoxItem.fromJson(e))
                    .toList();

                return ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) =>
                      _buildReviewCard(items[index], isAdmin),
                );
              },
            ),
          ),
          if (isAdmin) _buildAdminInput(),
        ],
      ),
    );
  }

  Widget _buildReviewCard(TrustBoxItem item, bool isAdmin) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.type == 'image' && item.imgUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.imgUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey)),
              ),
            ),
          if (item.message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                item.message,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('dd MMM yyyy, hh:mm a').format(item.dateTime),
                style: const TextStyle(color: Colors.white24, fontSize: 10),
              ),
              if (isAdmin)
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _editingItemId = item.id;
                          _messageController.text = item.message;
                        });
                        _scrollToBottom();
                      },
                      child: const Icon(Icons.edit_outlined,
                          color: Colors.blue, size: 18),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _confirmDelete(item),
                      child: const Icon(Icons.delete_outline,
                          color: AppColors.red, size: 18),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdminInput() {
    final isEditing = _editingItemId != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF161B22),
        boxShadow: [
          BoxShadow(
              color: Colors.black54, blurRadius: 10, offset: Offset(0, -2))
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEditing)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.edit, color: Colors.blue, size: 14),
                    const SizedBox(width: 8),
                    const Text('Editing message...',
                        style: TextStyle(color: Colors.blue, fontSize: 12)),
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
                if (!isEditing)
                  IconButton(
                    icon: const Icon(Icons.image, color: AppColors.neonPurple),
                    onPressed: () =>
                        _pickAndUploadImages(_messageController.text.trim()),
                  ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText:
                          isEditing ? 'Edit message...' : 'Type a message...',
                      hintStyle:
                          const TextStyle(color: AppColors.textSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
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
                        shape: BoxShape.circle),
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

  Future<void> _sendTextMessage() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) return;

    if (_editingItemId != null) {
      try {
        final id = _editingItemId!;
        // Fetch current item to preserve other fields (like imgUrl)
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
          'message': message, // Attach current message to the image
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
        title:
            const Text('Delete Review', style: TextStyle(color: Colors.white)),
        content: const Text('Delete this item permanently?',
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
