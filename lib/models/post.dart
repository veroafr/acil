class Post {
  final int id;
  final String slug;              // 👈 Added field
  final String title;
  final String excerpt;
  final String content;
  final List<int> featureMediaIds;
  final String? featuredImageUrl; // ← URL da imagem destacada
  final String? authorName;       // ← Nome do autor
  final String? date;             // ← Data ISO
  final String? link;             // 👈 Optional: full permalink

  Post({
    required this.id,
    required this.slug,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.featureMediaIds,
    this.featuredImageUrl,
    this.authorName,
    this.date,
    this.link,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    // 1️⃣ ID de featured_media
    List<int> mediaIds = [];
    if (json['featured_media'] != null) {
      if (json['featured_media'] is int) {
        mediaIds = [json['featured_media']];
      } else if (json['featured_media'] is List) {
        mediaIds = List<int>.from(json['featured_media']);
      }
    }

    // 2️⃣ URL da imagem destacada (se vier embutida)
    String? imageUrl;
    try {
      if (json['_embedded'] != null &&
          json['_embedded']['wp:featuredmedia'] != null &&
          json['_embedded']['wp:featuredmedia'][0]['source_url'] != null) {
        imageUrl = json['_embedded']['wp:featuredmedia'][0]['source_url'];
      }
    } catch (_) {
      imageUrl = null;
    }

    // 3️⃣ Nome do autor (opcional)
    String? author;
    try {
      if (json['_embedded']?['author'] != null &&
          json['_embedded']['author'][0]?['name'] != null) {
        author = json['_embedded']['author'][0]['name'];
      }
    } catch (_) {
      author = null;
    }

    // 4️⃣ Construção do objeto Post
    return Post(
      id: json['id'] ?? 0,
      slug: json['slug'] ?? '',             // 👈 safe parse
      title: json['title']?['rendered'] ?? '',
      excerpt: json['excerpt']?['rendered'] ?? '',
      content: json['content']?['rendered'] ?? '',
      featureMediaIds: mediaIds,
      featuredImageUrl: imageUrl,
      authorName: author,
      date: json['date'],
      link: json['link'],                   // 👈 Optional permalink
    );
  }
}
