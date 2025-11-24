import 'dart:convert';
import 'dart:core';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class SociosFile {
  final int id;
  final String title;
  final String url;
  final DateTime? uploadedAt;

  SociosFile({
    required this.id,
    required this.title,
    required this.url,
    this.uploadedAt,
  });

  factory SociosFile.fromJson(Map<String, dynamic> j) {
    return SociosFile(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      title: j['title'] ?? j['name'] ?? 'Documento',
      url: j['url'] ?? j['source_url'] ?? '',
      uploadedAt: j['date'] != null ? DateTime.tryParse('${j['date']}') : null,
    );
  }
}

class SociosFilesService {
  final _storage = const FlutterSecureStorage();
  String get baseUrl => dotenv.env['WP_BASE_URL'] ?? '';

  /// Public: trae SOLO posts de la categoría "docs_associados"
  Future<List<SociosFile>> fetchMemberFiles() async {
    if (baseUrl.isEmpty) {
      throw Exception('WP_BASE_URL não configurado no .env');
    }

    final token = await _storage.read(key: 'jwt');

    // 1) Resolver el ID de la categoría por slug
    final catId = await _resolveCategoryIdBySlug(
      slug: 'docs_associados',
      token: token,
    );
    if (catId == null) {
      // Si no existe la categoría, devolvemos vacío
      return const <SociosFile>[];
    }

    // 2) Traer posts de esa categoría
    // _embed para obtener adjuntos; _fields para limitar payload
    final postsUri = Uri.parse(
      '$baseUrl/wp-json/wp/v2/posts'
      '?categories=$catId'
      '&_embed'
      '&per_page=50'
      '&_fields=id,title,date,acf,content,_embedded',
    );

    final postsResp = await http.get(
      postsUri,
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (postsResp.statusCode != 200) {
      throw Exception('Falha ao buscar posts: ${postsResp.statusCode} ${postsResp.reasonPhrase}');
    }

    final data = jsonDecode(postsResp.body);
    if (data is! List) return const <SociosFile>[];

    final List<SociosFile> results = [];
    for (final e in data) {
      try {
        final int id = e['id'] is int ? e['id'] : int.tryParse('${e['id']}') ?? 0;
        final String title = (e['title']?['rendered'] ?? 'Documento').toString();
        final DateTime? date = e['date'] != null ? DateTime.tryParse('${e['date']}') : null;

        // 3) Detectar URL del PDF
        final String? pdfUrl =
            _getPdfFromAcf(e) ??
            _getPdfFromEmbedded(e) ??
            _getPdfFromContent(e);

        if (pdfUrl != null && pdfUrl.isNotEmpty) {
          results.add(SociosFile(id: id, title: title, url: pdfUrl, uploadedAt: date));
        }
      } catch (_) {
        // Ignoramos elementos mal formados para no cortar la lista completa
      }
    }

    return results;
  }

  // ========== Helpers ==========

  /// Resuelve el ID de una categoría de WP por su slug.
  Future<int?> _resolveCategoryIdBySlug({required String slug, String? token}) async {
    final uri = Uri.parse(
      '$baseUrl/wp-json/wp/v2/categories?slug=$slug&_fields=id,slug',
    );
    final resp = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (resp.statusCode != 200) return null;
    final data = jsonDecode(resp.body);
    if (data is! List || data.isEmpty) return null;

    final first = data.first;
    final id = first['id'];
    return id is int ? id : int.tryParse('$id');
  }

  /// Intenta extraer PDF desde ACF (campo 'arquivo_pdf' como URL o como objeto con 'url').
  String? _getPdfFromAcf(dynamic postJson) {
    final acf = postJson['acf'];
    if (acf is! Map) return null;

    final file = acf['arquivo_pdf'];
    if (file == null) return null;

    if (file is Map) {
      final url = file['url']?.toString();
      if (url != null && url.toLowerCase().endsWith('.pdf')) return url;
      // si no termina con .pdf igual lo devolvemos, por si es ruta limpia
      return url;
    } else if (file is String) {
      if (file.toLowerCase().endsWith('.pdf')) return file;
      return file;
    }
    return null;
  }

  /// Intenta extraer PDF desde adjuntos embebidos (_embedded.wp:attachment) filtrando por mime_type PDF.
  String? _getPdfFromEmbedded(dynamic postJson) {
    final embedded = postJson['_embedded'];
    if (embedded is! Map) return null;

    final attachments = embedded['wp:attachment'];
    if (attachments is! List || attachments.isEmpty) return null;

    // Busca el primer attachment con mime_type de PDF
    for (final a in attachments) {
      final mime = (a['mime_type'] ?? '').toString().toLowerCase();
      if (mime.contains('pdf')) {
        final String? url = a['source_url']?.toString();
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return null;
  }

  /// Fallback: intenta encontrar la primera URL *.pdf en el contenido del post.
  String? _getPdfFromContent(dynamic postJson) {
    final content = postJson['content']?['rendered'];
    if (content is! String || content.isEmpty) return null;

    // Búsqueda simple de links terminados en .pdf
    final regex = RegExp(r'https?:\/\/[^\s"<>]+\.pdf', caseSensitive: false);
    final match = regex.firstMatch(content);
    if (match != null) {
      return match.group(0);
    }
    return null;
  }
}
