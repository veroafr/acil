import 'package:acil_webpage/models/event.dart';
import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/post_service.dart'; // Ensure this matches your service name

class EventViewModel extends ChangeNotifier {
  final WordpressService _service = WordpressService();

  List<Event> events = [];
  bool isLoading = false;
  String? error;

  int _page = 1;
  final int _perPage = 12;
  bool hasMore = true;

  /// 🔹 Carga de eventos (con opción para filtrar por categoría)
  Future<void> loadEvents({int? categoryId}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _page = 1;
      
      if (categoryId != null) {
        events = await _service.fetchEventsByCategory(
          categoryId,
          page: _page,
          perPage: _perPage,
        );
      } else {
        events = await _service.fetchEvents(
          page: _page,
          perPage: _perPage,
        );
      }

      hasMore = events.length == _perPage;
    } catch (e) {
      error = e.toString();
      events = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
