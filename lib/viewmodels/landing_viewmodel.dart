// lib/viewmodels/landing_viewmodel.dart
import 'package:flutter/foundation.dart';
import '../services/post_service.dart'; // ou '../services/wordpress_service.dart'
import '../models/post.dart';

/// ID da categoria "Patrocinadores"
const int kSponsorCategoryId = 5;

/// ID da categoria "Notícias" (ajuste se for diferente)
const int kNoticiasCategoryId = 3;

class LandingViewModel extends ChangeNotifier {
  // Passa a categoria de patrocinadores para ser excluída das buscas
  final WordpressService _service =
      WordpressService(sponsorCategoryIds: const [kSponsorCategoryId]);

  bool isLoading = true;
  String? error;

  List<Post> featuredPosts = [];
  List<Post> latestPosts = [];
  Post? latestNews;

  Future<void> loadData() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      // 🚫 Busca posts EXCLUINDO a categoria de "Patrocinadores"
      final allPosts = await _service.fetchPostsExceptSponsors(perPage: 10);

      // Carousel: 3 primeiros
      featuredPosts = allPosts.take(3).toList();

      // Últimas notícias: próximos 5
      latestPosts = allPosts.take(5).toList();

      // Última notícia da categoria "Notícias"
      final latest =
          await _service.fetchPostsByCategory(kNoticiasCategoryId, perPage: 1);
      latestNews = latest.isNotEmpty ? latest.first : null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadData();
}
