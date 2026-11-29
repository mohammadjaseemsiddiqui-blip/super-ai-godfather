import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Real API client for the FastAPI backend.
/// Base URL is configurable in Settings (default: http://localhost:8000,
/// or the server's Tailscale IP when accessing remotely).
/// Every method performs a real HTTP call — no fake data.
class ApiService {
  static const String _baseUrlKey = 'api_base_url';
  static const String _tokenKey = 'jwt_token';

  Future<String> get baseUrl async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_baseUrlKey) ?? 'http://localhost:8000';
  }

  Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, url);
  }

  Future<String?> get _token async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Map<String, String>> get _headers async {
    final token = await _token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> health() async {
    final res = await http.get(Uri.parse('${await baseUrl}/health'));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> register(String email, String password, String name) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/auth/register'),
      headers: await _headers,
      body: jsonEncode({'email': email, 'password': password, 'full_name': name}),
    );
    if (res.statusCode != 201) throw Exception(_error(res));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, data['access_token'] as String);
  }

  Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/auth/login'),
      headers: await _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw Exception(_error(res));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, data['access_token'] as String);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Sends a message to the Master AI Agent.
  /// Throws with the backend's exact message when Ollama is unreachable
  /// (HTTP 503) — the app shows that error, never a fake reply.
  Future<Map<String, dynamic>> chat(String message, {int? conversationId}) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/chat'),
      headers: await _headers,
      body: jsonEncode({'message': message, 'conversation_id': conversationId}),
    );
    if (res.statusCode != 200) throw Exception(_error(res));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> dashboard() async {
    final res = await http.get(
      Uri.parse('${await baseUrl}/dashboard'),
      headers: await _headers,
    );
    if (res.statusCode != 200) throw Exception(_error(res));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> listProjects() async => _getList('/projects');
  Future<List<dynamic>> listLeads() async => _getList('/leads');
  Future<List<dynamic>> listTasks() async => _getList('/tasks');
  Future<List<dynamic>> listLogs() async => _getList('/logs');

  Future<Map<String, dynamic>> createProject(String name, String type) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/projects'),
      headers: await _headers,
      body: jsonEncode({'name': name, 'type': type}),
    );
    if (res.statusCode != 201) throw Exception(_error(res));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createTaskVia(String title, bool requiresApproval) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/tasks'),
      headers: await _headers,
      body: jsonEncode({'title': title, 'requires_approval': requiresApproval}),
    );
    if (res.statusCode != 201) throw Exception(_error(res));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> approveTask(int taskId) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/tasks/$taskId/approve'),
      headers: await _headers,
    );
    if (res.statusCode != 200) throw Exception(_error(res));
  }

  Future<void> rejectTask(int taskId) async {
    final res = await http.post(
      Uri.parse('${await baseUrl}/tasks/$taskId/reject'),
      headers: await _headers,
    );
    if (res.statusCode != 200) throw Exception(_error(res));
  }

  Future<List<dynamic>> _getList(String path) async {
    final res = await http.get(
      Uri.parse('${await baseUrl}$path'),
      headers: await _headers,
    );
    if (res.statusCode != 200) throw Exception(_error(res));
    return jsonDecode(res.body) as List<dynamic>;
  }

  String _error(http.Response res) {
    try {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['detail']?.toString() ?? 'Request failed (${res.statusCode})';
    } catch (_) {
      return 'Request failed (${res.statusCode})';
    }
  }
}
