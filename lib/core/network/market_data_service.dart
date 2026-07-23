import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import '../models/quote.dart';
import '../models/tip.dart';
import 'api_client.dart';

class MarketDataService {
  final Dio _dio = Dio();
  final ApiClient _apiClient = ApiClient.instance;

  Future<Quote?> fetchQuote(String symbol) async {
    try {
      final formattedSymbol =
          symbol.startsWith('^') ? symbol : '${symbol.trim().toUpperCase()}.NS';
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final url =
          'https://query1.finance.yahoo.com/v8/finance/chart/$formattedSymbol?interval=1m&range=1d&.ts=$timestamp';

      final response = await _dio.get(url);
      if (response.statusCode == 200 && response.data != null) {
        return Quote.fromYahooJson(response.data, symbol);
      }
    } catch (e) {
      print('Error fetching quote for $symbol: $e');
    }
    return null;
  }

  Future<List<Tip>> fetchTips() async {
    try {
      // Trying Firestore first
      final snapshot = await _apiClient.collection('Tips').get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => Tip.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
      }

      // Fallback to Realtime Database
      final rtdbSnapshot = await _apiClient.ref('Tips').get();
      if (rtdbSnapshot.exists) {
        final data = rtdbSnapshot.value;
        if (data is List) {
          return data
              .where((e) => e != null)
              .map((e) => Tip.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        } else if (data is Map) {
          return data.values
              .map((e) => Tip.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      }

      // Fallback to REST API
      final response = await _apiClient.getTips();
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List).map((e) => Tip.fromJson(e)).toList();
      }
    } catch (e) {
      print('Error fetching tips: $e');
    }
    return [];
  }

  Stream<List<Tip>> getTipsStream() {
    // Prefer Firestore stream
    return _apiClient.collection('Tips').snapshots().map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => Tip.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
      }
      return [];
    });
  }

  /// Migrates data from Realtime Database to Firestore
  Future<void> migrateDataToFirestore() async {
    try {
      final rtdbSnapshot = await _apiClient.ref('Tips').get();
      if (rtdbSnapshot.exists) {
        final data = rtdbSnapshot.value;
        List<Tip> tips = [];
        if (data is List) {
          tips = data
              .where((e) => e != null)
              .map((e) => Tip.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        } else if (data is Map) {
          tips = data.values
              .map((e) => Tip.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }

        final batch = _apiClient.firestore.batch();
        final collection = _apiClient.collection('Tips');

        for (var tip in tips) {
          // Use company name as document ID to avoid duplicates
          final docRef = collection
              .doc(tip.company.replaceAll(RegExp(r'[./#$\[\]]'), '_'));
          batch.set(docRef, {
            'company': tip.company,
            'bs': tip.bs,
            'buyPrice': tip.buyPrice,
            'sellRate': tip.sellRate,
            'price': tip.price,
            'stopLoss': tip.stopLoss,
            'time': tip.time,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }

        await batch.commit();
        print('Migration to Firestore completed successfully');
      }
    } catch (e) {
      print('Migration Error: $e');
      rethrow;
    }
  }

  bool isMarketOpen() {
    final now = DateTime.now();
    // Indian Market hours: 9:15 AM to 3:30 PM (Mon-Fri)
    // This is a simplified check, ideally should account for IST timezone if running elsewhere
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday)
      return false;

    final istNow = now.toUtc().add(const Duration(hours: 5, minutes: 30));
    final marketOpen = DateTime(istNow.year, istNow.month, istNow.day, 9, 15);
    final marketClose = DateTime(istNow.year, istNow.month, istNow.day, 15, 30);

    return istNow.isAfter(marketOpen) && istNow.isBefore(marketClose);
  }
}
