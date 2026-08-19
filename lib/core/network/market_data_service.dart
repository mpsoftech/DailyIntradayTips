import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';
import '../models/tip.dart';
import '../models/stock_item.dart';
import '../models/ipo_item.dart';
import '../models/ipo_detail.dart';
import '../config/env_config.dart';
import 'api_client.dart';

class MarketDataService {
  final Dio _dio = Dio(BaseOptions(
    headers: {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
    },
  ));
  final ApiClient _apiClient = ApiClient.instance;

  Map<String, String>? _symbolMap;

  Future<void> _ensureSymbolMapLoaded() async {
    if (_symbolMap != null) return;
    try {
      final data = await rootBundle.loadString('assets/data/nse_symbol.csv');
      final lines = data.split('\n');
      final map = <String, String>{};

      for (var line in lines) {
        final tokens = line.split(',');
        if (tokens.length >= 3 && tokens[0].trim() != 'Token') {
          map[tokens[1].trim().toUpperCase()] = tokens[2].trim();
        }
      }
      _symbolMap = map;
    } catch (e) {
      print('Error loading nse_symbol.csv: $e');
      _symbolMap = {};
    }
  }

  Future<List<IpoItem>> fetchIpos(String status) async {
    try {
      final firestoreIpos = await fetchIposFromFirestore(status);
      if (firestoreIpos.isNotEmpty) {
        return firestoreIpos;
      }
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

        for (var i = 0; i < ipos.length; i++) {
          final gmpData = await fetchGmpData(ipos[i].symbol);
          if (gmpData != null) {
            final avgGmp = gmpData['avgGmp'] as double;
            final premium = (avgGmp / ipos[i].maximumPrice) * 100;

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
    try {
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
        var quote = Quote.fromYahooJson(response.data, symbol);
        await _ensureSymbolMapLoaded();
        final lookupSymbol = symbol.toUpperCase().replaceAll('.NS', '').trim();
        final csvName = _symbolMap?[lookupSymbol];
        if (csvName != null) {
          quote = quote.copyWith(companyName: csvName);
        }
        await prefs.setString(cacheKey, json.encode(quote.toJson()));
        return quote;
      }
    } catch (e) {
      print('Error fetching quote for $symbol: $e');
    }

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

  Future<List<Quote>> fetchQuotesBatch(List<String> symbols) async {
    if (symbols.isEmpty) return [];

    final List<Quote> allQuotes = [];
    const int chunkSize = 50;

    for (var i = 0; i < symbols.length; i += chunkSize) {
      try {
        final end =
            (i + chunkSize < symbols.length) ? i + chunkSize : symbols.length;
        final chunk = symbols.sublist(i, end);

        final formattedSymbols = chunk
            .map((s) => s.startsWith('^') ? s : '${s.trim().toUpperCase()}.NS')
            .join(',');

        // Using query2 which is often less restricted for certain regions
        final url =
            'https://query2.finance.yahoo.com/v7/finance/quote?symbols=${formattedSymbols}';

        final response = await _dio.get(url,
            options: Options(headers: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            }));

        if (response.statusCode == 200 && response.data != null) {
          final List<dynamic> result = response.data['quoteResponse']['result'];
          final chunkQuotes =
              result.map((json) => Quote.fromYahooQuoteJson(json)).toList();
          allQuotes.addAll(chunkQuotes);
        }
      } catch (e) {
        print('Error fetching chunk starting at $i: $e');
      }

      if (symbols.length > chunkSize) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    if (allQuotes.isEmpty) return [];

    await _ensureSymbolMapLoaded();
    return allQuotes.map((q) {
      final lookupSymbol = q.symbol.toUpperCase().replaceAll('.NS', '').trim();
      final csvName = _symbolMap?[lookupSymbol];
      return csvName != null ? q.copyWith(companyName: csvName) : q;
    }).toList();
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
      final snapshot = await _apiClient.collection('Tips').get();
      if (snapshot.docs.isNotEmpty) {
        final tips = snapshot.docs
            .map((doc) => Tip.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
        tips.sort((a, b) {
          if (a.targetDone != b.targetDone) {
            return a.targetDone ? 1 : -1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
        });
        return tips;
      }

      final response = await _apiClient.getTips();
      if (response.statusCode == 200 && response.data is List) {
        final tips =
            (response.data as List).map((e) => Tip.fromJson(e)).toList();
        tips.sort((a, b) {
          if (a.targetDone != b.targetDone) {
            return a.targetDone ? 1 : -1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
        });
        return tips;
      }
    } catch (e) {
      print('Error fetching tips: $e');
    }
    return [];
  }

  Stream<List<Tip>> getTipsStream() {
    return _apiClient.collection('Tips').snapshots().map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final tips = snapshot.docs
            .map((doc) => Tip.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
        tips.sort((a, b) {
          if (a.targetDone != b.targetDone) {
            return a.targetDone ? 1 : -1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
        });
        return tips;
      }
      return [];
    });
  }

  bool isMarketOpen() {
    final now = DateTime.now();
    final istNow = now.toUtc().add(const Duration(hours: 5, minutes: 30));

    if (istNow.weekday == DateTime.saturday ||
        istNow.weekday == DateTime.sunday) {
      return false;
    }

    final currentTimeInMinutes = istNow.hour * 60 + istNow.minute;
    const marketOpenMinutes = 9 * 60 + 15; // 9:15 AM
    const marketCloseMinutes = 15 * 60 + 30; // 3:30 PM

    return currentTimeInMinutes >= marketOpenMinutes &&
        currentTimeInMinutes < marketCloseMinutes;
  }

  Future<void> incrementTipViews(String symbol) async {
    try {
      final docId = symbol.replaceAll(RegExp(r'[./#$\[\]]'), '_');
      await _apiClient.collection('Tips').doc(docId).update({
        'views': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing views for $symbol: $e');
    }
  }

  Future<void> updateTipTargetStatus(String symbol, bool isDone) async {
    try {
      final docId = symbol.replaceAll(RegExp(r'[./#$\[\]]'), '_');
      final updateData = {
        'targetDone': isDone,
      };

      await _apiClient.collection('Tips').doc(docId).update(updateData);
    } catch (e) {
      print('Error updating target status for $symbol: $e');
      rethrow;
    }
  }

  // --- Firestore IPO Management ---

  Future<List<IpoItem>> fetchGoodIposFromFirestore() async {
    try {
      final snapshot = await _apiClient.collection('GoodIPOs').get();
      return snapshot.docs
          .map((doc) => IpoItem.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching Good IPOs: $e');
      return [];
    }
  }

  Future<void> saveGoodIpoToFirestore(IpoItem ipo) async {
    try {
      await _apiClient.collection('GoodIPOs').doc(ipo.id).set(ipo.toJson());
    } catch (e) {
      print('Error saving Good IPO: $e');
      rethrow;
    }
  }

  Future<void> deleteGoodIpoFromFirestore(String id) async {
    try {
      await _apiClient.collection('GoodIPOs').doc(id).delete();
    } catch (e) {
      print('Error deleting Good IPO: $e');
      rethrow;
    }
  }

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

  Future<List<String>> getAllEquitySymbols() async {
    try {
      final data = await rootBundle.loadString('assets/data/nse_symbol.csv');
      final lines = data.split('\n');
      final symbols = <String>[];

      for (var line in lines) {
        final tokens = line.split(',');
        if (tokens.length >= 2 && tokens[0].trim() != 'Token') {
          final symbol = tokens[1].trim().toUpperCase();
          // Stricter filtering for real equities:
          // Alphabetic only, max 10 chars, no special chars
          if (RegExp(r'^[A-Z]{1,10}$').hasMatch(symbol) &&
              !symbol.startsWith('NIFTY') &&
              !symbol.startsWith('INDIAVIX')) {
            symbols.add(symbol);
          }
        }
      }

      // Let's take a balanced number. 500 is usually enough to find top gainers
      // without hitting rate limits too hard.
      return symbols.take(500).toList();
    } catch (e) {
      print('Error getting equity symbols: $e');
      return [];
    }
  }
}
