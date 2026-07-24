import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../config/env_config.dart';

/// Ports `ApiClient.kt` / `NetworkModule.kt` (OkHttp + Retrofit + logging
/// interceptor) to Dio. Endpoint paths mirror `Constants.kt`:
///   Tips, CurrentIPO, ListedIPO, User, Date, SpecialDate, TipsDate,
///   SpecialTipsChat, AppNews, ChatBotAttribute, ChatBotMessage, Button,
///   Views, MembershipChat, Purchase, SpecialTipsViews, Login_User
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.serverBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
    _db = FirebaseDatabase.instance;
    _firestore = FirebaseFirestore.instance;
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;
  late final FirebaseDatabase _db;
  late final FirebaseFirestore _firestore;

  Dio get dio => _dio;
  FirebaseDatabase get db => _db;
  FirebaseFirestore get firestore => _firestore;

  // Firebase Realtime Database Helpers
  DatabaseReference get rootRef => _db.ref(EnvConfig.firebaseRoot);
  DatabaseReference ref(String path) =>
      _db.ref('${EnvConfig.firebaseRoot}/$path');

  // Firestore Helpers
  CollectionReference collection(String path) => _firestore
      .collection(EnvConfig.firebaseRoot)
      .doc('Data')
      .collection(path);
  DocumentReference doc(String path) =>
      _firestore.doc('${EnvConfig.firebaseRoot}/Data/$path');

  // Auth
  Future<Response> loginUser(Map<String, dynamic> body) =>
      _dio.post('/Login_User', data: body);

  // Home / Tips
  Future<Response> getTips() => _dio.get('/Tips');

  // Realtime Tips from Firebase (Auto switches Live/Dev)
  Stream<DatabaseEvent> getTipsStream() => ref('Tips').onValue;

  Future<Response> getAppNews() => _dio.get('/AppNews');
  Future<Response> getTipsDate() => _dio.get('/TipsDate');

  // IPO
  Future<Response> getCurrentIpo() => _dio.get('/CurrentIPO');
  Future<Response> getListedIpo() => _dio.get('/ListedIPO');

  // Chat / Membership
  Future<Response> getChatBotAttribute() => _dio.get('/ChatBotAttribute');
  Future<Response> postChatBotMessage(Map<String, dynamic> body) =>
      _dio.post('/ChatBotMessage', data: body);
  Future<Response> getSpecialTipsChat() => _dio.get('/SpecialTipsChat');
  Future<Response> getMembershipChat() => _dio.get('/MembershipChat');
  Future<Response> postPurchase(Map<String, dynamic> body) =>
      _dio.post('/Purchase', data: body);

  // Trust Box / Special Tips Chat
  Stream<List<Map<String, dynamic>>> getTrustBoxStream() {
    return collection('TrustBox')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList());
  }

  Future<void> saveTrustBoxItem(Map<String, dynamic> item) async {
    final id = item['id'];
    // Save to Firestore
    await collection('TrustBox').doc(id).set(item);
    // Sync to Realtime Database
    await ref('SpecialTipsChat/$id').set(item);
  }

  Future<void> deleteTrustBoxItem(String id, String? imageUrl) async {
    // 1. Delete from Firestore
    await collection('TrustBox').doc(id).delete();

    // 2. Delete from RTDB
    await ref('SpecialTipsChat/$id').remove();

    // 3. Delete from Storage if image exists
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final storageRef = FirebaseStorage.instance.refFromURL(imageUrl);
        await storageRef.delete();
      } catch (e) {
        // Log error but don't fail the whole operation if storage delete fails
        print('Error deleting image from storage: $e');
      }
    }
  }

  // Special Tips Review
  Stream<List<Map<String, dynamic>>> getSpecialTipsReviewStream() {
    return collection('SpecialTipsReview')
        .orderBy('date', descending: false) // Usually chronologically for chat
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList());
  }

  Future<void> saveSpecialTipsReviewItem(Map<String, dynamic> item) async {
    final id = item['id'];
    await collection('SpecialTipsReview').doc(id).set(item);
    await ref('SpecialTipsReview/$id').set(item);
  }

  Future<void> deleteSpecialTipsReviewItem(String id, String? imageUrl) async {
    await collection('SpecialTipsReview').doc(id).delete();
    await ref('SpecialTipsReview/$id').remove();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(imageUrl).delete();
        print('Deleted SpecialTipsReview image from storage: $imageUrl');
      } catch (e) {
        print('Error deleting SpecialTipsReview image from storage: $e');
      }
    }
  }

  // News (AppNews and GlobalNews)
  Stream<List<Map<String, dynamic>>> getNewsStream(String category) {
    // category should be 'AppNews' or 'GlobalNews'
    return collection(category)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList());
  }

  Future<void> saveNewsItem(String category, Map<String, dynamic> item) async {
    final id = item['id'];
    await collection(category).doc(id).set(item);
    await ref('$category/$id').set(item);
  }

  Future<void> deleteNewsItem(
      String category, String id, String? imageUrl) async {
    await collection(category).doc(id).delete();
    await ref('$category/$id').remove();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(imageUrl).delete();
        print('Deleted $category image from storage: $imageUrl');
      } catch (e) {
        print('Error deleting $category image from storage: $e');
      }
    }
  }

  Future<Response> postViews(Map<String, dynamic> body) =>
      _dio.post('/Views', data: body);
  Future<Response> getSpecialTipsViews() => _dio.get('/SpecialTipsViews');
}
