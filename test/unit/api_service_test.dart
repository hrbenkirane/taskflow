import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskflow/services/api_service.dart';

void main() {
  group('ApiService', () {
    test('fetchTodos returns list of todos on success', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/todos');
        return http.Response(
          json.encode([
            {'id': 1, 'title': 'Todo 1', 'completed': false},
            {'id': 2, 'title': 'Todo 2', 'completed': true},
          ]),
          200,
        );
      });

      final apiService = ApiService(client: mockClient);
      final todos = await apiService.fetchTodos();

      expect(todos, hasLength(2));
      expect(todos[0]['title'], 'Todo 1');
      expect(todos[1]['completed'], true);
    });

    test('fetchTodos throws on error status', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final apiService = ApiService(client: mockClient);

      expect(
        () => apiService.fetchTodos(),
        throwsA(isA<ApiException>()),
      );
    });

    test('fetchTodo returns single todo', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/todos/1');
        return http.Response(
          json.encode({'id': 1, 'title': 'Todo 1', 'completed': false}),
          200,
        );
      });

      final apiService = ApiService(client: mockClient);
      final todo = await apiService.fetchTodo(1);

      expect(todo['id'], 1);
      expect(todo['title'], 'Todo 1');
    });

    test('createTodo sends POST request and returns response', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Content-Type'], 'application/json');
        final body = json.decode(request.body);
        expect(body['title'], 'New Todo');
        return http.Response(
          json.encode({'id': 201, 'title': 'New Todo'}),
          201,
        );
      });

      final apiService = ApiService(client: mockClient);
      final result =
          await apiService.createTodo({'title': 'New Todo', 'completed': false});

      expect(result['id'], 201);
      expect(result['title'], 'New Todo');
    });

    test('createTodo throws on error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Bad Request', 400);
      });

      final apiService = ApiService(client: mockClient);

      expect(
        () => apiService.createTodo({'title': 'Test'}),
        throwsA(isA<ApiException>()),
      );
    });

    test('fetchUsers returns list of users', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/users');
        return http.Response(
          json.encode([
            {'id': 1, 'name': 'User 1'},
            {'id': 2, 'name': 'User 2'},
          ]),
          200,
        );
      });

      final apiService = ApiService(client: mockClient);
      final users = await apiService.fetchUsers();

      expect(users, hasLength(2));
      expect(users[0]['name'], 'User 1');
    });

    test('ApiException toString includes message', () {
      final exception = ApiException('test error');
      expect(exception.toString(), contains('test error'));
    });
  });
}
