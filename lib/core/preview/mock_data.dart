import '../models/user_model.dart';
import '../models/tip.dart';
import '../models/quote.dart';

class MockData {
  static final user = UserModel(
    uid: 'mock_uid',
    name: 'John Doe',
    phone: '9876543210',
    status: 'premium',
    plan: 'gold',
    coins: 500,
    accuracy: '98%',
    picksFollowed: 12,
    expiryDate: DateTime.now().add(const Duration(days: 30)),
  );

  static final guestUser = UserModel(
    uid: 'guest_uid',
    name: 'Guest User',
    phone: '',
    status: 'user',
    plan: 'free',
    coins: 0,
    accuracy: '0%',
    picksFollowed: 0,
  );

  static final tip = Tip(
    company: 'RELIANCE',
    bs: 'BUY',
    price: '2600',
    stopLoss: '2450',
    buyPrice: '2500',
    time: '10:30 AM',
    category: 'Intraday',
    targetDone: false,
    updatedAt: DateTime.now().millisecondsSinceEpoch,
    sellRate: '',
  );

  static final quote = Quote(
    symbol: 'RELIANCE',
    currentPrice: 2550.0,
    change: 50.0,
    percentChange: 2.0,
    open: 2500.0,
    previousClose: 2500.0,
    highPrice: 12,
    lowPrice: 12,
    openPrice: 12,
    timestamp: 12,
  );

  static final nifty = Quote(
    symbol: '^NSEI',
    currentPrice: 24500.0,
    change: 150.0,
    percentChange: 0.62,
    open: 24350.0,
    previousClose: 24350.0,
    highPrice: 12,
    lowPrice: 12,
    openPrice: 12,
    timestamp: 12,
  );

  static final bankNifty = Quote(
    symbol: '^NSEBANK',
    currentPrice: 52000.0,
    change: -200.0,
    percentChange: -0.38,
    open: 52200.0,
    previousClose: 52200.0,
    highPrice: 12,
    lowPrice: 12,
    openPrice: 12,
    timestamp: 12,
  );
}
