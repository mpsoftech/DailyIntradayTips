import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import '../../features/profile/profile_provider.dart';
import '../../features/home/home_provider.dart';
import '../../core/router/auth_state.dart';
import '../../core/models/tip.dart';
import '../../core/models/quote.dart';
import '../../core/network/market_data_service.dart';
import 'mock_data.dart';

class MockProviders {
  static List<Override> get common => [
        userProvider.overrideWithValue(AsyncValue.data(MockData.user)),
        authControllerProvider.overrideWith((ref) => AuthControllerMock()),
        homeProvider.overrideWith((ref) => HomeNotifierMock()),
      ];
}

class AuthControllerMock extends AuthController {
  AuthControllerMock() : super();

  @override
  AuthState get state => const AuthState(
        isLoggedIn: true,
        isAdmin: false,
        isInitialized: true,
        uid: 'mock_uid',
      );
}

class HomeNotifierMock extends HomeNotifier {
  HomeNotifierMock() : super(MarketDataServiceMock());

  @override
  HomeState get state => HomeState(
        nifty: MockData.nifty,
        bankNifty: MockData.bankNifty,
        sensex: MockData.nifty,
        tips: [MockData.tip],
        isMarketOpen: true,
        isLoading: false,
        quotes: {'RELIANCE': MockData.quote},
      );

  @override
  Future<void> fetchInitialData() async {}

  @override
  void startPolling() {}
}

class MarketDataServiceMock extends MarketDataService {
  @override
  Stream<List<Tip>> getTipsStream() => const Stream.empty();

  @override
  Future<List<Tip>> fetchTips() async => [];

  @override
  Future<Quote?> fetchQuote(String symbol) async => null;

  @override
  bool isMarketOpen() => false;
}
