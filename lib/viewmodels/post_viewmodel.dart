import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/post_service.dart'; // Asegurate de que se llame así (WordpressService)

class PostViewModel extends ChangeNotifier {
  final WordpressService _service = WordpressService();

  List<Post> posts = [];
  bool isLoading = false;
  String? error;

  // paginación simple
  int _page = 1;
  final int _perPage = 12;
  bool hasMore = true;

  /// 🔹 Carga general o por categoría
  Future<void> loadPosts({int? categoryId}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _page = 1;
      List<Post> result;

      if (categoryId != null) {
        // 👉 Filtra por categoría (usado en Eventos)
        result = await _service.fetchPostsByCategory(
          categoryId,
          page: _page,
          perPage: _perPage,
        );
      } else {
        // 👉 Posts normales (Noticias, Landing, etc.)
        result = await _service.fetchPosts(
          perPage: _perPage,
          page: _page,
        );
      }

      posts = result;
      hasMore = result.length == _perPage;
    } catch (e) {
      error = e.toString();
      posts = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
