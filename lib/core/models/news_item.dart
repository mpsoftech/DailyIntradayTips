class NewsItem {
  final String id;
  final String content;
  final String date; // Unix timestamp string or ISO 8601 string
  final String type; // 'text' or 'image'
  final String? imgUrl;
  final String? title;
  final String? url;
  final String? source;

  NewsItem({
    required this.id,
    required this.content,
    required this.date,
    required this.type,
    this.imgUrl,
    this.title,
    this.url,
    this.source,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: (json['id'] ?? json['uuid'])?.toString() ?? '',
      content: (json['content'] ??
              json['snippet'] ??
              json['description'] ??
              json['summary'] ??
              '')
          .toString(),
      date: json['date']?.toString() ?? json['published_at']?.toString() ?? '',
      type: json['type'] ?? (json['image_url'] != null ? 'image' : 'text'),
      imgUrl: json['imgUrl'] ?? json['image_url'],
      title: json['title'],
      url: json['url'],
      source: json['source'] is Map ? json['source']['name'] : json['source'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'date': date,
      'type': type,
      'imgUrl': imgUrl,
      'title': title,
      'url': url,
      'source': source,
    };
  }

  DateTime get dateTime {
    if (date.isEmpty) return DateTime.now();

    // Try Unix timestamp first
    final seconds = int.tryParse(date);
    if (seconds != null) {
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    }

    // Try ISO 8601
    return DateTime.tryParse(date) ?? DateTime.now();
  }
}
