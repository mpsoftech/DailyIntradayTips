import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/auth_state.dart';
import '../../core/network/api_client.dart';
import '../../core/services/notification_service.dart';
import '../../core/models/news_item.dart';
import 'news_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      floatingActionButton: isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 90),
              child: FloatingActionButton(
                onPressed: _showAddNewsDialog,
                backgroundColor: AppColors.neonPurple,
                child:
                    const Icon(Icons.add_comment_rounded, color: Colors.white),
              ),
            )
          : null,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'News & Updates',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(30),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: AppColors.neonPurple,
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'App News'),
                Tab(text: 'Global News'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNewsList('AppNews', isAdmin),
          _buildNewsList('GlobalNews', isAdmin),
        ],
      ),
    );
  }

  Widget _buildNewsList(String category, bool isAdmin) {
    if (category == 'GlobalNews') {
      final newsState = ref.watch(globalNewsProvider);

      if (newsState.isLoading && newsState.items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (newsState.items.isEmpty) {
        return const Center(
          child: Text(
            'No Global News at the moment',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        );
      }

      return _buildNewsListView(newsState.items, isAdmin, category);
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: ApiClient.instance.getNewsStream(category),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'No $category at the moment',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        final items = snapshot.data!.map((e) => NewsItem.fromJson(e)).toList();

        return _buildNewsListView(items, isAdmin, category);
      },
    );
  }

  Widget _buildNewsListView(
      List<NewsItem> items, bool isAdmin, String category) {
    return RefreshIndicator(
      onRefresh: () async {
        if (category == 'GlobalNews') {
          await ref.read(globalNewsProvider.notifier).fetchNews();
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final prevItem = index > 0 ? items[index - 1] : null;
          final showDivider = _shouldShowDateDivider(prevItem, item);

          return Column(
            children: [
              if (showDivider) _buildDateDivider(item.dateTime),
              _buildNewsCard(item, isAdmin, category),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  bool _shouldShowDateDivider(NewsItem? prevItem, NewsItem currentItem) {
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
      padding: const EdgeInsets.symmetric(vertical: 16),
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

  Widget _buildNewsCard(NewsItem item, bool isAdmin, String category) {
    final hasImage = item.type == 'image' && item.imgUrl != null;

    return GestureDetector(
      onTap: item.url != null
          ? () async {
              final uri = Uri.tryParse(item.url!);
              if (uri != null && await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            }
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasImage)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () => _viewImage(item.imgUrl!),
                      child: Image.network(
                        item.imgUrl!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.white.withValues(alpha: 0.05),
                            child: const Center(
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.white.withValues(alpha: 0.05),
                          child: const Center(
                              child:
                                  Icon(Icons.broken_image, color: Colors.grey)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _buildCategoryBadge(category),
                    ),
                    if (isAdmin && category == 'AppNews')
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton(
                          icon: const Icon(Icons.delete_forever_rounded,
                              color: Colors.redAccent, size: 22),
                          onPressed: () => _confirmDelete(category, item),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hasImage)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCategoryBadge(category),
                        if (isAdmin && category == 'AppNews')
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.red, size: 20),
                            onPressed: () => _confirmDelete(category, item),
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                  if (!hasImage) const SizedBox(height: 12),
                  if (item.title != null) ...[
                    Text(
                      item.title!,
                      style: const TextStyle(
                        color: AppColors.neonGold,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  _buildSelectableLinkifyText(item.content),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          color: Colors.white24, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('hh:mm a').format(item.dateTime),
                        style: const TextStyle(
                            color: Colors.white24, fontSize: 10),
                      ),
                      const Spacer(),
                      Text(
                        item.source?.toUpperCase() ?? 'DAILY INTRADAY TIPS',
                        style: TextStyle(
                          color: AppColors.neonGold.withValues(alpha: 0.5),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String category) {
    final isApp = category == 'AppNews';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isApp ? AppColors.neonBlue : AppColors.neonPurple)
            .withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isApp ? AppColors.neonBlue : AppColors.neonPurple)
              .withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        isApp ? 'APP UPDATE' : 'MARKET NEWS',
        style: TextStyle(
          color: isApp ? AppColors.neonBlue : AppColors.neonPurple,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSelectableLinkifyText(String text) {
    final List<TextSpan> children = [];
    final urlRegExp = RegExp(
      r'((https?|ftp|file):\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?',
      caseSensitive: false,
    );

    int lastMatchEnd = 0;
    for (final match in urlRegExp.allMatches(text)) {
      // Add text before match
      if (match.start > lastMatchEnd) {
        children.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: const TextStyle(color: Colors.white),
        ));
      }

      final url = match.group(0)!;
      children.add(TextSpan(
        text: url,
        style: const TextStyle(
          color: Colors.blue,
          decoration: TextDecoration.underline,
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () async {
            final uri =
                Uri.tryParse(url.startsWith('http') ? url : 'https://$url');
            if (uri != null && await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
      ));

      lastMatchEnd = match.end;
    }

    // Add remaining text
    if (lastMatchEnd < text.length) {
      children.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: const TextStyle(color: Colors.white),
      ));
    }

    return SelectableText.rich(
      TextSpan(children: children),
      style: const TextStyle(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  void _showAddNewsDialog() {
    final contentController = TextEditingController();
    String selectedCategory =
        _tabController.index == 0 ? 'AppNews' : 'GlobalNews';
    XFile? selectedImage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgDarkCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Add News',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Category Selector
                Row(
                  children: [
                    const Text('Category:',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: selectedCategory,
                      dropdownColor: AppColors.bgDarkCard,
                      style: const TextStyle(color: Colors.white),
                      items: ['AppNews', 'GlobalNews'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setDialogState(() => selectedCategory = val!),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Image Preview/Picker
                GestureDetector(
                  onTap: () async {
                    final image =
                        await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setDialogState(() => selectedImage = image);
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(File(selectedImage!.path),
                                fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  color: AppColors.neonPurple),
                              SizedBox(height: 4),
                              Text('Add Image (Optional)',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: contentController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Enter news content...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonPurple),
              onPressed: () async {
                if (contentController.text.isEmpty && selectedImage == null)
                  return;

                Navigator.pop(context);
                _postNews(
                    selectedCategory, contentController.text, selectedImage);
              },
              child: const Text('Post News'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _postNews(String category, String content, XFile? image) async {
    try {
      String? imageUrl;
      if (image != null) {
        final fileName = 'news_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageRef =
            FirebaseStorage.instance.ref().child('news/$fileName');
        final uploadTask = await storageRef.putData(await image.readAsBytes(),
            SettableMetadata(contentType: 'image/jpeg'));
        imageUrl = await uploadTask.ref.getDownloadURL();
      }

      final id = ApiClient.instance.collection(category).doc().id;
      final item = {
        'id': id,
        'content': content,
        'date': (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
        'type': imageUrl != null ? 'image' : 'text',
        'imgUrl': imageUrl,
      };

      await ApiClient.instance.saveNewsItem(category, item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('News posted successfully!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Post failed: $e')));
      }
    }
  }

  void _confirmDelete(String category, NewsItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        title: const Text('Delete News', style: TextStyle(color: Colors.white)),
        content: const Text('Delete this news item permanently?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiClient.instance
                  .deleteNewsItem(category, item.id, item.imgUrl);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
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
              minScale: 0.5,
              maxScale: 4.0,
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
}
