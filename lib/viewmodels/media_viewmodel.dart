import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/media.dart';

class MediaViewModel extends ChangeNotifier {
  Future<Media?> fetchMedia(int id) async {
    final url = Uri.parse("http://mandramirezport-himalayas.nord:8080/wp-json/wp/v2/media/$id");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Media.fromJson(json.decode(response.body));
    }
    return null;
  }
}
