import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../config/env_config.dart';

/// Central API client for the application.
/// Handles Dio for REST and Firebase Firestore for real-time data.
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
    _firestore = FirebaseFirestore.instance;
    _functions = FirebaseFunctions.instance;
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;
  late final FirebaseFirestore _firestore;
  late final FirebaseFunctions _functions;

  Dio get dio => _dio;
  FirebaseFirestore get firestore => _firestore;
  FirebaseFunctions get functions => _functions;

  // Razorpay Standard Payments (Cloud Functions)
  Future<Map<String, dynamic>> createOrder(String uid, String plan) async {
    final result = await _functions.httpsCallable('createorder').call({
      'uid': uid,
      'plan': plan,
      'root': EnvConfig.firebaseRoot,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<void> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    await _functions.httpsCallable('verifypayment').call({
      'orderId': orderId,
      'paymentId': paymentId,
      'signature': signature,
      'root': EnvConfig.firebaseRoot,
    });
  }

  // IPO Management (Cloud Functions)
  Future<Map<String, dynamic>> syncIpoData() async {
    final result = await _functions.httpsCallable('syncipodata').call({
      'root': EnvConfig.firebaseRoot,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<void> updateIpoManual(String ipoId, Map<String, dynamic> data,
      {String? adminUid}) async {
    await _functions.httpsCallable('updateipomanual').call({
      'ipoId': ipoId,
      'data': data,
      'root': EnvConfig.firebaseRoot,
      'adminUid': adminUid,
    });
  }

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
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList(),
        );
  }

  Future<void> saveTrustBoxItem(Map<String, dynamic> item) async {
    final id = item['id'];
    // Save to Firestore only
    await collection('TrustBox').doc(id).set(item);
  }

  Future<void> deleteTrustBoxItem(String id, String? imageUrl) async {
    // 1. Delete from Firestore
    await collection('TrustBox').doc(id).delete();

    // 2. Delete from Storage if image exists
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final storageRef = FirebaseStorage.instance.refFromURL(imageUrl);
        await storageRef.delete();
      } catch (e) {
        print('Error deleting image from storage: $e');
      }
    }
  }

  // Special Tips Review
  Stream<List<Map<String, dynamic>>> getSpecialTipsReviewStream() {
    return collection('NiftyTips')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList(),
        );
  }

  Future<void> saveSpecialTipsReviewItem(Map<String, dynamic> item) async {
    final id = item['id'];
    await collection('NiftyTips').doc(id).set(item);
  }

  Future<void> deleteSpecialTipsReviewItem(String id, String? imageUrl) async {
    await collection('NiftyTips').doc(id).delete();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(imageUrl).delete();
        print('Deleted NiftyTips image from storage: $imageUrl');
      } catch (e) {
        print('Error deleting NiftyTips image from storage: $e');
      }
    }
  }

  // User Management
  Stream<List<Map<String, dynamic>>> getUsersStream() {
    return collection('Users').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList(),
        );
  }

  Future<void> updateUser(Map<String, dynamic> userData) async {
    final uid = userData['uid'];
    if (uid == null) throw Exception('User ID is required for update');
    await collection('Users').doc(uid).set(userData, SetOptions(merge: true));
  }

  Future<void> updateUserLastActive(String uid) async {
    try {
      await collection('Users').doc(uid).update({
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // If document doesn't exist, we don't want to create a partial one.
      // This is expected for users who haven't finished the onboarding/login flow.
      print(
          'Note: Could not update lastActive for user $uid (doc may not exist yet)');
    }
  }

  Future<void> deleteUser(String uid) async {
    await collection('Users').doc(uid).delete();
  }

  Future<void> updateUserCoins(
    String uid,
    int coinsChange, {
    bool updateSpin = false,
    bool updateDaily = false,
  }) async {
    final Map<String, dynamic> updates = {
      'coins': FieldValue.increment(coinsChange),
    };
    if (updateSpin) {
      updates['lastSpinAt'] = FieldValue.serverTimestamp();
    }
    if (updateDaily) {
      updates['lastDailyRewardAt'] = FieldValue.serverTimestamp();
    }
    await collection('Users').doc(uid).update(updates);
  }

  // News (AppNews and GlobalNews)
  Stream<List<Map<String, dynamic>>> getNewsStream(String category) {
    return collection(category)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList(),
        );
  }

  Future<void> saveNewsItem(String category, Map<String, dynamic> item) async {
    final id = item['id'];
    await collection(category).doc(id).set(item);
  }

  Future<void> deleteNewsItem(
    String category,
    String id,
    String? imageUrl,
  ) async {
    await collection(category).doc(id).delete();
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
