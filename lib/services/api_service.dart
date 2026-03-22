import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl;
  final http.Client _client;

  ApiService({
    this.baseUrl = 'https://jsonplaceholder.typicode.com',
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<List<Map<String, dynamic>>> fetchTodos() async {
    final response = await _client.get(Uri.parse('$baseUrl/todos?_limit=20'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw ApiException('Failed to fetch todos: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> fetchTodo(int id) async {
    final response = await _client.get(Uri.parse('$baseUrl/todos/$id'));
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw ApiException('Failed to fetch todo $id: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> createTodo(Map<String, dynamic> data) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/todos'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    if (response.statusCode == 201) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw ApiException('Failed to create todo: ${response.statusCode}');
  }

  Future<List<Map<String, dynamic>>> fetchUsers() async {
    final response = await _client.get(Uri.parse('$baseUrl/users?_limit=10'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw ApiException('Failed to fetch users: ${response.statusCode}');
  }

  void dispose() {
    _client.close();
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}
