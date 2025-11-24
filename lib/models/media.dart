class Media {
  final int id;
  final String url;
  final String? title;

  Media({
    required this.id,
    required this.url,
    this.title,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['id'],
      url: json['source_url'], // WP returns the direct image URL
      title: json['title']?['rendered'],
    );
  }
}
