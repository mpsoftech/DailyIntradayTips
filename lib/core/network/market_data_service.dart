import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';
import '../models/tip.dart';
import '../models/stock_item.dart';
import '../models/ipo_item.dart';
import '../models/ipo_detail.dart';
import '../config/env_config.dart';
import 'api_client.dart';

class MarketDataService {
  final Dio _dio = Dio();
  final ApiClient _apiClient = ApiClient.instance;

  Future<List<IpoItem>> fetchIpos(String status) async {
    try {
      // 1. Try Firestore first
      final firestoreIpos = await fetchIposFromFirestore(status);
      if (firestoreIpos.isNotEmpty) {
        return firestoreIpos;
      }

      // 2. Fallback to API
      return fetchIposFromApi(status);
    } catch (e) {
      print('Error fetching IPOs ($status): $e');
    }
    return <IpoItem>[];
  }

  Future<List<IpoItem>> fetchIposFromApi(String status) async {
    try {
      final response = await _dio.get(
        'https://api.upstox.com/v2/ipos?status=$status&issue_type=regular&page_number=1&records=30',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${EnvConfig.upstoxAccessToken}',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonResponse = response.data is String
            ? json.decode(response.data)
            : response.data;

        final List<dynamic> data = jsonResponse['data'] ?? [];
        List<IpoItem> ipos = data.map((e) => IpoItem.fromJson(e)).toList();

        // Add GMP and Premium calculation
        for (var i = 0; i < ipos.length; i++) {
          final gmpData = await fetchGmpData(ipos[i].symbol);
          if (gmpData != null) {
            final avgGmp = gmpData['avgGmp'] as double;
            final premium = (avgGmp / ipos[i].maximumPrice) * 100;

            // Updating the item with calculated values
            ipos[i] = IpoItem(
              id: ipos[i].id,
              symbol: ipos[i].symbol,
              name: ipos[i].name,
              status: ipos[i].status,
              isin: ipos[i].isin,
              issueType: ipos[i].issueType,
              issueSize: ipos[i].issueSize,
              industry: ipos[i].industry,
              minimumPrice: ipos[i].minimumPrice,
              maximumPrice: ipos[i].maximumPrice,
              biddingStartDate: ipos[i].biddingStartDate,
              biddingEndDate: ipos[i].biddingEndDate,
              totalSubscription: ipos[i].totalSubscription,
              gmpValue: avgGmp,
              premiumPercentage: premium,
            );
          }
        }
        return ipos;
      }
    } catch (e) {
      print('Error fetching IPOs from Upstox API ($status): $e');
    }
    return [];
  }

  Future<Map<String, double>?> fetchGmpData(String symbol) async {
    // This is a placeholder. In a real scenario, you would fetch this from
    // an unofficial market source or your own backend.
    try {
      // For demonstration, returning mock values based on symbol
      if (symbol == 'INDOMIM') {
        return {'minGmp': 160.0, 'maxGmp': 164.0, 'avgGmp': 162.0};
      }
      return {'avgGmp': 25.0 + (symbol.length % 10 * 10)};
    } catch (e) {
      return null;
    }
  }

  Future<IpoDetail?> fetchIpoDetail(String id) async {
    try {
      final response = await _dio.get(
        'https://api.upstox.com/v2/ipos/$id',
        options: Options(
          headers: {
            'Authorization':
                'Bearer eyJ0eXAiOiJKV1QiLCJrZXlfaWQiOiJza192MS4wIiwiYWxnIjoiSFMyNTYifQ.eyJzdWIiOiIyS0NEUFoiLCJqdGkiOiI2YTYzMGYwMTAwOWUzYzAyMzBkYWI2M2IiLCJpc011bHRpQ2xpZW50IjpmYWxzZSwiaXNQbHVzUGxhbiI6ZmFsc2UsImlhdCI6MTc4NDg3NjgwMSwiaXNzIjoidWRhcGktZ2F0ZXdheS1zZXJ2aWNlIiwiZXhwIjoxNzg0OTMwNDAwfQ.sKtxs1doYA1E9WTVlp6aMithJpNgWaScHqshxlu2zzw',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonResponse = response.data is String
            ? json.decode(response.data)
            : response.data;
        final detail = IpoDetail.fromJson(jsonResponse['data']);

        // Add GMP calculation for Detail
        final gmpData = await fetchGmpData(detail.symbol);
        if (gmpData != null) {
          final avgGmp = gmpData['avgGmp'] as double;
          final premium = (avgGmp / detail.maximumPrice) * 100;

          return IpoDetail(
            id: detail.id,
            symbol: detail.symbol,
            name: detail.name,
            status: detail.status,
            isin: detail.isin,
            issueType: detail.issueType,
            issueSize: detail.issueSize,
            industry: detail.industry,
            minimumPrice: detail.minimumPrice,
            maximumPrice: detail.maximumPrice,
            biddingStartDate: detail.biddingStartDate,
            biddingEndDate: detail.biddingEndDate,
            dailyStartTime: detail.dailyStartTime,
            dailyEndTime: detail.dailyEndTime,
            faceValue: detail.faceValue,
            tickSize: detail.tickSize,
            lotSize: detail.lotSize,
            minimumQuantity: detail.minimumQuantity,
            cutOffPrice: detail.cutOffPrice,
            listingPrice: detail.listingPrice,
            listingExchange: detail.listingExchange,
            rhpUrl: detail.rhpUrl,
            drhpUrl: detail.drhpUrl,
            timeline: detail.timeline,
            registrarInfo: detail.registrarInfo,
            totalSubscription: detail.totalSubscription,
            gmpValue: avgGmp,
            premiumPercentage: premium,
          );
        }
        return detail;
      }
    } catch (e) {
      print('Error fetching IPO detail ($id): $e');
    }
    return null;
  }

  Future<Quote?> fetchQuote(String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'cached_finnhub_$symbol';

    try {
      final formattedSymbol =
          symbol.startsWith('^') ? symbol : '${symbol.trim().toUpperCase()}.NS';
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final url =
          'https://query1.finance.yahoo.com/v8/finance/chart/$formattedSymbol?interval=1m&range=1d&.ts=$timestamp';

      final response = await _dio.get(url);
      if (response.statusCode == 200 && response.data != null) {
        final quote = Quote.fromYahooJson(response.data, symbol);

        // Save to cache mirroring Kotlin: PreferenceManager.getInstance().saveObject("cached_finnhub_$symbol", quote)
        await prefs.setString(cacheKey, json.encode(quote.toJson()));
        return quote;
      }
    } catch (e) {
      print('Error fetching quote for $symbol: $e');
    }

    // Fallback to cache mirroring Kotlin logic
    final cachedData = prefs.getString(cacheKey);
    if (cachedData != null) {
      try {
        return Quote.fromJson(json.decode(cachedData));
      } catch (e) {
        print('Error parsing cached quote: $e');
      }
    }

    return null;
  }

  Future<List<StockItem>> searchSymbols(String query) async {
    try {
      final response = await _dio.get(
          'https://query2.finance.yahoo.com/v1/finance/search?q=$query&quotesCount=10&newsCount=0');

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> quotes = response.data['quotes'] ?? [];
        return quotes.map((item) {
          final symbol = item['symbol'] ?? '';
          return StockItem(
            token: '',
            symbol: symbol,
            name: item['shortname'] ?? item['longname'] ?? symbol,
            isOption: item['quoteType'] == 'OPTION',
          );
        }).toList();
      }
    } catch (e) {
      print('Error searching symbols API: $e');
    }
    return [];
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

  // --- Firestore IPO Management ---

  Future<List<IpoItem>> fetchIposFromFirestore(String status) async {
    try {
      final snapshot = await _apiClient
          .collection('IPOs')
          .where('status', isEqualTo: status)
          .get();

      return snapshot.docs
          .map((doc) => IpoItem.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching IPOs from Firestore: $e');
      return [];
    }
  }

  Future<List<IpoItem>> getAllIposFromFirestore() async {
    try {
      final snapshot = await _apiClient.collection('IPOs').get();
      return snapshot.docs
          .map((doc) => IpoItem.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching all IPOs from Firestore: $e');
      return [];
    }
  }

  Future<void> saveIpoToFirestore(IpoItem ipo) async {
    try {
      await _apiClient.collection('IPOs').doc(ipo.id).set(ipo.toJson());
    } catch (e) {
      print('Error saving IPO to Firestore: $e');
      rethrow;
    }
  }

  Future<void> deleteIpoFromFirestore(String id) async {
    try {
      await _apiClient.collection('IPOs').doc(id).delete();
    } catch (e) {
      print('Error deleting IPO from Firestore: $e');
      rethrow;
    }
  }
}
