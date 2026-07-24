class NewsItem {
  final String id;
  final String content;
  final String date; // Unix timestamp string
  final String type; // 'text' or 'image'
  final String? imgUrl;
  final String? title; // For image attachments

  NewsItem({
    required this.id,
    required this.content,
    required this.date,
    required this.type,
    this.imgUrl,
    this.title,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id'] ?? '',
      content: json['content'] ?? '',
      date: json['date'] ?? '',
      type: json['type'] ?? 'text',
      imgUrl: json['imgUrl'],
      title: json['title'],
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
    };
  }

  DateTime get dateTime {
    final seconds = int.tryParse(date) ?? 0;
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  }
}
