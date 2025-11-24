// lib/services/post_service.dart
import 'dart:convert';
import 'package:acil_webpage/models/event.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/post.dart';
import '../models/sponsor.dart';

class WordpressService {
  /// Seu domínio WP
  final String baseUrl = "http://mandramirezport-himalayas.nord:8080";

  /// IDs de categorias que representam "sponsors" (quando NÃO é CPT).
  final List<int> sponsorCategoryIds;

  WordpressService({this.sponsorCategoryIds = const []});

  // --------------------------
  // Helpers
  // --------------------------

  /// --------------------------
  /// Post único por ID
  /// --------------------------
  Future<Post>? fetchPostById(int id) async {
    try {
      final url = "$baseUrl/wp-json/wp/v2/posts/$id?_embed";
      final uri = Uri.parse(url);
      final res = await http.get(uri).timeout(const Duration(seconds: 12));

      if (res.statusCode != 200) {
        throw Exception("HTTP ${res.statusCode}: ${res.reasonPhrase}");
      }

      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) {
        return Post.fromJson(body);
      } else {
        throw Exception("Resposta inesperada (não é objeto JSON).");
      }
    } catch (e) {
      throw Exception("Erro ao obter post #$id: $e");
    }
  }

  /// Post único por SLUG (com estrutura de data completa)
  Future<Post?> fetchPostBySlug(String fullSlug) async {
    try {
      // Normalize: remove leading/trailing slashes
      final normalized = fullSlug.trim().replaceAll(RegExp(r'^/|/$'), '');
      debugPrint("🔎 fetchPostBySlug → '$normalized'");

      // Extract the actual post slug (last segment)
      final parts = normalized.split('/');
      final postSlug = parts.last;
      
      debugPrint("📝 Post slug: '$postSlug'");

      // Query by slug - this is fast and indexed
      final url = "$baseUrl/wp-json/wp/v2/posts"
          "?slug=$postSlug"
          "&status=publish"
          "&_embed";
      
      final list = await _fetchPosts(url);
      
      if (list.isEmpty) {
        debugPrint("❌ No post found with slug '$postSlug'");
        return null;
      }
      
      // If we have the date structure, verify it matches
      if (parts.length >= 4) {
        // Expected format: 2025/11/06/post-name
        final year = parts[0];
        final month = parts[1];
        final day = parts[2];
        
        for (final post in list) {
          if (post.link == null) continue;
          
          // Parse the WordPress link and check if date matches
          final uri = Uri.parse(post.link!);
          final linkPath = uri.path.replaceAll(RegExp(r'^/|/$'), '');
          
          debugPrint("  Comparing: '$normalized' vs '$linkPath'");
          
          // Check if the link contains the full path structure
          if (linkPath == normalized || linkPath.endsWith(normalized)) {
            debugPrint("✅ Found exact match: ${post.link}");
            return post;
          }
          
          // Alternative: check if date components match
          if (post.link!.contains('/$year/$month/$day/') && 
              post.slug == postSlug) {
            debugPrint("✅ Found by date + slug: ${post.link}");
            return post;
          }
        }
      }
      
      // Fallback: if only one post matches the slug, return it
      if (list.length == 1) {
        debugPrint("✅ Single match found: ${list.first.link}");
        return list.first;
      }
      
      debugPrint("⚠️ Multiple posts found, but none matched full path");
      return null;
      
    } catch (e, st) {
      debugPrint("🔥 fetchPostBySlug error: $e\n$st");
      return null;
    }
  }




  Future<List<dynamic>> _fetchList(String url) async {
    try {
      final uri = Uri.parse(url);
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        debugPrint(res.body);
        throw Exception("HTTP ${res.statusCode}: ${res.reasonPhrase}");
      }
      final body = jsonDecode(res.body);
      if (body is List) return body;
      throw Exception("Resposta inesperada (não é lista).");
    } catch (e) {
      throw Exception("Erro ao obter lista: $e");
    }
  }

  Future<List<Post>> _fetchPosts(String url) async {
    try {
      final data = await _fetchList(url);
      List<Post> returnVal = data.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
      for (Post e in returnVal) {
        debugPrint(e.title);
      }
      return returnVal;
    } catch (e) {
      throw Exception("Erro ao obter posts: $e");
    }
  }

  // --------------------------
  // Posts / Páginas
  // --------------------------

  /// Últimos posts (publicados, com _embed, ordenados)
  Future<List<Post>> fetchPosts({int perPage = 12, int page = 1}) async {
    final url = "$baseUrl/wp-json/wp/v2/posts"
        "?status=publish"
        "&orderby=date&order=desc"
        "&per_page=$perPage&page=$page"
        "&_embed";
    return _fetchPosts(url);
  }

  /// Posts por categoria
  Future<List<Post>> fetchPostsByCategory(
    int categoryId, {
    int page = 1,
    int perPage = 12,
  }) async {
    final url = "$baseUrl/wp-json/wp/v2/posts"
        "?categories=$categoryId"
        "&status=publish"
        "&orderby=date&order=desc"
        "&per_page=$perPage&page=$page"
        "&_embed";
    return _fetchPosts(url);
  }

  /// Página estática por slug (ex.: 'sobre-nos')
  Future<Post?> fetchPageBySlug(String slug) async {
    final url = "$baseUrl/wp-json/wp/v2/pages"
        "?slug=$slug"
        "&status=publish"
        "&_embed";
    final list = await _fetchPosts(url);
    if (list.isEmpty) return null;
    return list.first;
  }

  /// TODOS os posts EXCETO sponsors (quando sponsors é CATEGORIA)
  Future<List<Post>> fetchPostsExceptSponsors({
    int perPage = 12,
    int page = 1,
    List<int>? extraCategoriesExclude,
  }) async {
    final exclude = <int>[
      ...sponsorCategoryIds,
      ...(extraCategoriesExclude ?? const []),
    ];
    final excludeParam =
        exclude.isEmpty ? '' : '&categories_exclude=${exclude.join(",")}';

    final url = "$baseUrl/wp-json/wp/v2/posts"
        "?status=publish"
        "&orderby=date&order=desc"
        "&per_page=$perPage&page=$page"
        "$excludeParam"
        "&_embed";

    return _fetchPosts(url);
  }

  // --------------------------
  // Events (custom post type)
  // --------------------------

  /// Fetch events from WordPress REST API
  Future<List<Event>> fetchEvents({
    int page = 1,
    int perPage = 12,
  }) async {
    final url = "$baseUrl/wp-json/wp/v2/posts"
        "?status=publish"
        "&orderby=date&order=desc"
        "&per_page=$perPage&page=$page"
        "&_embed";
    
    return _fetchEvents(url);
  }

  /// Fetch events by category
  Future<List<Event>> fetchEventsByCategory(
    int categoryId, {
    int page = 1,
    int perPage = 12,
  }) async {
    final url = "$baseUrl/wp-json/wp/v2/posts"
        "?categories=$categoryId"
        "&status=publish"
        "&orderby=date&order=desc"
        "&per_page=$perPage&page=$page"
        "&_embed";
    
    return _fetchEvents(url);
  }

  // Helper to convert API response to Event objects
  Future<List<Event>> _fetchEvents(String url) async {
    try {
      final data = await _fetchList(url);
      return data.map((e) => Event.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception("Erro ao obter eventos: $e");
    }
  }

  Future<List<Sponsor>> fetchAllSponsors() async {
    final url = "$baseUrl/wp-json/wp/v2/sponsor/";
    final data = await _fetchList(url);
    String debugString = "";
    for (var element in data) {
      debugString += element.toString() + "\n";
    }
    debugPrint("-------------------------- FETCHING SPONSORS: --------------------------\n$debugString");
    final list = data
        .map((e) => Sponsor.fromWpPost(e as Map<String, dynamic>))
        .toList();

    
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
    
  }
  // --------------------------
  // Sponsors
  // --------------------------

  /// Sponsors **via categoria** (não CPT).
  /// ⚠️ Corrigido: `orderby=title` (posts comuns não suportam `menu_order`)
  Future<List<Sponsor>> fetchSponsorsByCategory(
    int categoryId, {
    int perPage = 100,
    int page = 1,
  }) async {
    final url = "$baseUrl/wp-json/wp/v2/posts"
        "?categories=$categoryId"
        "&status=publish"
        "&per_page=$perPage&page=$page"
        "&orderby=title&order=asc"
        "&_embed";
    final data = await _fetchList(url);
    final list = data
        .map((e) => Sponsor.fromWpPost(e as Map<String, dynamic>))
        .toList();

    // Se quiser ter certeza que vem ordenado por nome mesmo que a API mude:
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  /// Sponsors **via CPT** (opcional). Funciona se você registrou um post type "sponsor".
  Future<List<Sponsor>> fetchSponsorsCPT({
    int perPage = 50,
    int page = 1,
  }) async {
    final url = "$baseUrl/wp-json/wp/v2/sponsor"
        "?status=publish"
        "&per_page=$perPage&page=$page";

    final res = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 12));

    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode}: ${res.reasonPhrase}");
    }

    final body = jsonDecode(res.body);
    if (body is! List) throw Exception("Unexpected response format.");

    final sponsors = <Sponsor>[];

    for (final item in body) {
      final j = Map<String, dynamic>.from(item);
      final mediaId = j["featured_media"] as int? ?? 0;

      // media endpoint must ALSO be public:
      final imgUrl = await fetchMediaFileUrl(mediaId);

      sponsors.add(
        Sponsor(
          id: j["id"] as int,
          name: (j["title"]?["rendered"] ?? "").toString(),
          imageUrl: imgUrl,
          link: j["link"] as String?,
        ),
      );
    }

    return sponsors;
  }



  Future<String?> fetchMediaFileUrl(int mediaId) async {
    if (mediaId == 0) return null;

    final uri = Uri.parse("$baseUrl/wp-json/wp/v2/media/$mediaId");
    final res = await http.get(uri);

    if (res.statusCode != 200) return null;

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body["source_url"] as String?;
  }



}
