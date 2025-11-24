import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';

class WordpressCategoryService {
  final String baseUrl = "http://mandramirezport-himalayas.nord:8080";

  /// Fetch all categories
  Future<List<Category>> fetchCategories({int perPage = 10, int page = 1}) async {
    final url = "$baseUrl/wp-json/wp/v2/categories?per_page=$perPage&page=$page";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load categories: ${response.statusCode}");
    }
  }

  /// Fetch a category by ID
  Future<Category> fetchCategoryById(int id) async {
    final url = "$baseUrl/wp-json/wp/v2/categories/$id";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return Category.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to load category $id: ${response.statusCode}");
    }
  }

  /// Search categories by name/slug
  Future<List<Category>> searchCategories(String query, {int perPage = 10}) async {
    final url = "$baseUrl/wp-json/wp/v2/categories?search=$query&per_page=$perPage";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception("Failed to search categories: ${response.statusCode}");
    }
  }
}
