import 'package:dio/dio.dart';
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
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  Dio get dio => _dio;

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

  // Misc
  Future<Response> getButton() => _dio.get('/Button');
  Future<Response> postViews(Map<String, dynamic> body) =>
      _dio.post('/Views', data: body);
  Future<Response> getSpecialTipsViews() => _dio.get('/SpecialTipsViews');
}
