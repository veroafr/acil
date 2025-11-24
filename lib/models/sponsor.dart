class Sponsor {
  final int id;
  final String name;
  final String? imageUrl;
  final String? link;

  Sponsor({
    required this.id,
    required this.name,
    this.imageUrl,
    this.link,
  });

  factory Sponsor.fromWpPost(Map<String, dynamic> j) {
    String? img;

    final embedded = j['_embedded'];
    if (embedded is Map) {
      final mediaList = embedded['wp:featuredmedia'];
      if (mediaList is List && mediaList.isNotEmpty) {
        final media = mediaList.first;
        if (media is Map && media['source_url'] is String) {
          img = (media['source_url'] as String).trim();
        }
      }
    }

    return Sponsor(
      id: j['id'] as int,
      name: (j['title']?['rendered'] ?? '').toString(),
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
      // Usa el link del post (que sí viene en el JSON)
      link: j['link'] as String?,
    );
  }
}
