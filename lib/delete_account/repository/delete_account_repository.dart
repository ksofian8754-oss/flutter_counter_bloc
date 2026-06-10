import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_counter_bloc/delete_account/models/delete_account_model.dart';

class DeleteAccountRepository {
  final http.Client httpClient;

  DeleteAccountRepository({required this.httpClient});

  Future<DeleteAccountModel> deleteAccount({required String password}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await httpClient.delete(
      Uri.parse('https://api.ppb.widiarrohman.my.id/api/users/delete'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'password': password,
      }),
    );

    final Map<String, dynamic> data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode == 200) {
      return DeleteAccountModel.fromMap(data);
    } else {
      throw Exception(data['message']?.toString() ?? 'Gagal menghapus akun');
    }
  }
}
