// lib/viewmodels/about_viewmodel.dart
import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/post_service.dart'; // <- Asegúrate que este archivo existe y compila

class AboutViewModel extends ChangeNotifier {
  final WordpressService _service = WordpressService();

  Post? page;
  bool isLoading = false;
  String? error;

  Future<void> load({String slug = 'sobre-nos'}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      page = await _service.fetchPageBySlug(slug);
      if (page == null) {
        error = 'Página não encontrada ($slug).';
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
