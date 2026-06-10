import 'dart:convert';

import 'package:flutter_counter_bloc/product/model/product_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProductRepository {
  final http.Client httpClient;
  static const String _baseUrl = 'https://api.ppb.widiarrohman.my.id/api/products';

  ProductRepository({required this.httpClient});

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  List<ProductModel> _parseList(String body) {
    final decoded = jsonDecode(body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().map(ProductModel.fromMap).toList();
    }
    return [];
  }

  ProductModel _parseOne(String body) {
    final decoded = jsonDecode(body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
    if (data is Map<String, dynamic>) return ProductModel.fromMap(data);
    throw Exception('Format data product tidak sesuai');
  }

  Future<List<ProductModel>> getProducts() async {
    final response = await httpClient.get(Uri.parse(_baseUrl), headers: await _headers());
    if (response.statusCode == 200) return _parseList(response.body);
    throw Exception('Gagal mengambil product: ${response.statusCode}');
  }

  Future<ProductModel> getProductById(int id) async {
    final response = await httpClient.get(Uri.parse('$_baseUrl/$id'), headers: await _headers());
    if (response.statusCode == 200) return _parseOne(response.body);
    throw Exception('Gagal mengambil detail product: ${response.statusCode}');
  }

  Future<ProductModel> createProduct({
    required int idCategory,
    required String name,
    required String description,
    required bool available,
    required int stock,
    required String expired,
  }) async {
    final response = await httpClient.post(
      Uri.parse(_baseUrl),
      headers: await _headers(),
      body: jsonEncode({
        'data': {
          'id_category': idCategory,
          'name': name,
          'description': description,
          'available': available,
          'stock': stock,
          'expired': expired,
        }
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) return _parseOne(response.body);
    throw Exception('Gagal menambah product: ${response.statusCode} ${response.body}');
  }

  Future<ProductModel> updateProduct({
    required int id,
    required int idCategory,
    required String name,
    required String description,
    required bool available,
    required int stock,
    required String expired,
  }) async {
    final response = await httpClient.put(
      Uri.parse('$_baseUrl/$id'),
      headers: await _headers(),
      body: jsonEncode({
        'data': {
          'id_category': idCategory,
          'name': name,
          'description': description,
          'available': available,
          'stock': stock,
          'expired': expired,
        }
      }),
    );
    if (response.statusCode == 200) return _parseOne(response.body);
    throw Exception('Gagal mengubah product: ${response.statusCode} ${response.body}');
  }

  Future<void> deleteProduct(int id) async {
    final response = await httpClient.delete(Uri.parse('$_baseUrl/$id'), headers: await _headers());
    if (response.statusCode == 200 || response.statusCode == 204) return;
    throw Exception('Gagal menghapus product: ${response.statusCode} ${response.body}');
  }
}
