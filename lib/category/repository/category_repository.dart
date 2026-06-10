import 'dart:convert';

import 'package:flutter_counter_bloc/category/model/category_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CategoryRepository {
  final http.Client httpClient;
  static const String _baseUrl = 'https://api.ppb.widiarrohman.my.id/api/categories';

  CategoryRepository({required this.httpClient});

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  List<CategoryModel> _parseList(String body) {
    final decoded = jsonDecode(body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromMap)
          .toList();
    }
    return [];
  }

  CategoryModel _parseOne(String body) {
    final decoded = jsonDecode(body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
    if (data is Map<String, dynamic>) return CategoryModel.fromMap(data);
    throw Exception('Format data category tidak sesuai');
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await httpClient.get(Uri.parse(_baseUrl), headers: await _headers());
    if (response.statusCode == 200) return _parseList(response.body);
    throw Exception('Gagal mengambil category: ${response.statusCode}');
  }

  Future<CategoryModel> getCategoryById(int id) async {
    final response = await httpClient.get(Uri.parse('$_baseUrl/$id'), headers: await _headers());
    if (response.statusCode == 200) return _parseOne(response.body);
    throw Exception('Gagal mengambil detail category: ${response.statusCode}');
  }

  Future<CategoryModel> createCategory({required String name, required String description}) async {
    final response = await httpClient.post(
      Uri.parse(_baseUrl),
      headers: await _headers(),
      body: jsonEncode({
        'data': {'name': name, 'description': description}
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) return _parseOne(response.body);
    throw Exception('Gagal menambah category: ${response.statusCode} ${response.body}');
  }

  Future<CategoryModel> updateCategory({required int id, required String name, required String description}) async {
    final response = await httpClient.put(
      Uri.parse('$_baseUrl/$id'),
      headers: await _headers(),
      body: jsonEncode({
        'data': {'name': name, 'description': description}
      }),
    );
    if (response.statusCode == 200) return _parseOne(response.body);
    throw Exception('Gagal mengubah category: ${response.statusCode} ${response.body}');
  }

  Future<void> deleteCategory(int id) async {
    final response = await httpClient.delete(Uri.parse('$_baseUrl/$id'), headers: await _headers());
    if (response.statusCode == 200 || response.statusCode == 204) return;
    throw Exception('Gagal menghapus category: ${response.statusCode} ${response.body}');
  }
}
