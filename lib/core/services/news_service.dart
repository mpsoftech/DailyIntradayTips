import 'package:dio/dio.dart';
import '../config/env_config.dart';
import '../models/news_item.dart';

class NewsService {
  NewsService._internal();
  static final NewsService instance = NewsService._internal();

  final Dio _dio = Dio();

  Future<List<NewsItem>> fetchGlobalNews() async {
    try {
      final apiKey = EnvConfig.marketauxApiKey;
      final url =
          "https://api.marketaux.com/v1/news/all?symbols=TSLA,AMZN,MSFT&filter_entities=true&language=en&api_token=$apiKey";

      final response = await _dio.get(url);

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((item) => NewsItem.fromJson(item)).toList();
      }
    } catch (e) {
      print('Error fetching global news: $e');
    }
    return [];
  }
}
