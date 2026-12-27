import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/artwork.dart';

/// طبقة الاتصال بـ ASP.NET Core. لا تستخدم بيانات تجريبية عند فشل الشبكة.
class MuseumApiService {
  MuseumApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<List<int>> searchIds(String query) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/artworks/search').replace(
      queryParameters: {'query': query, 'offset': '0', 'limit': '20'},
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 25));
    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw MuseumApiException(_message(body, 'تعذر البحث في المتحف.'));
    }
    final ids = (body['objectIds'] as List<dynamic>? ?? const <dynamic>[]);
    return ids.map((id) => id as int).toList();
  }

  Future<Artwork> getArtwork(int id) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/artworks/$id');
    final response = await _client.get(uri).timeout(const Duration(seconds: 25));
    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw MuseumApiException(_message(body, 'تعذر تحميل تفاصيل القطعة.'));
    }
    return Artwork.fromJson(body as Map<String, dynamic>);
  }

  String _message(dynamic body, String fallback) =>
      body is Map<String, dynamic> && body['message'] is String
          ? body['message'] as String
          : fallback;
}

class MuseumApiException implements Exception {
  const MuseumApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
