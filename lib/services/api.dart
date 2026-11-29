import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// API client for the FastAPI backend, with an OFFLINE LOCAL MODE.
///
/// How it works:
/// - Every method tries the backend first (base URL from Settings,
///   default http://localhost:8000, or the server's Tailscale IP).
/// - If the backend cannot be reached (connection refused, host lookup
///   failure, timeout), the method falls back to local storage on the
///   phone (SharedPreferences) instead of throwing. The flag
///   [isLocalMode] is set to true so screens can show an offline banner.
/// - Local auth: register() stores the owner's email plus a salted,
///   iterated hash of the password. The plain password is NEVER stored.
///   login() checks email + hash locally and creates a local session.
/// - Local data (projects, tasks, leads, logs) is stored as JSON lists
///   in SharedPreferences. Counts on the dashboard come from the real
///   locally stored records — never invented.
/// - chat() in local mode returns an honest message saying AI chat needs
///   the backend/Ollama, with setup steps. It NEVER returns a fake AI
///   reply.
class ApiService {
  static const String _baseUrlKey = 'api_base_url';
  static const String _tokenKey = 'jwt_token';

  // Local-mode storage keys.
  static const String _localEmailKey = 'local_user_email';
  static const String _localHashKey = 'local_user_password_hash';
  static const String _localSaltKey = 'local_user_password_salt';
  static const String _localNameKey = 'local_user_name';
  static const String _localProjectsKey = 'local_projects';
  static const String _localTasksKey = 'local_tasks';
  static const String _localLeadsKey = 'local_leads';
  static const String _localLogsKey = 'local_logs';

  /// True once a backend call has failed with a connection error and
  /// the service switched to local storage. Screens read this after
  /// calling dashboard() / health() to show the offline banner.
  bool isLocalMode = false;

  Future<String> get baseUrl async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_baseUrlKey) ?? 'http://localhost:8000';
  }

  Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, url);
    // A new base URL means the backend may be reachable again.
    isLocalMode = false;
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

  /// True for errors that mean "the backend is not reachable", as
  /// opposed to "the backend answered and said no" (e.g. wrong
  /// password). Only connection errors trigger the local fallback.
  bool _isConnectionError(Object e) {
    if (e is http.ClientException) return true;
    if (e is SocketException) return true;
    if (e is TimeoutException) return true;
    final text = e.toString();
    return text.contains('SocketException') ||
        text.contains('Connection refused') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection reset') ||
        text.contains('Network is unreachable');
  }

  void _enterLocalMode() {
    isLocalMode = true;
  }

  // ------------------------------------------------------------------
  // Password hashing (local mode only).
  //
  // No crypto package is bundled, so this is a salted, iterated
  // FNV-1a 64-bit hash — a deterministic one-way hash, NOT SHA-256 and
  // NOT a substitute for server-side bcrypt. It is good enough to
  // avoid storing the plain password on the phone; it is not
  // military-grade password storage. The salt is random per account.
  // ------------------------------------------------------------------
  String _hashPassword(String password, String salt) {
    var hash = 0xcbf29ce484222325; // FNV-1a 64-bit offset basis.
    const prime = 0x100000001b3;
    final input = '$salt::$password';
    // 1000 iterations so a plain lookup is not trivial.
    for (var round = 0; round < 1000; round++) {
      for (var i = 0; i < input.length; i++) {
        hash ^= input.codeUnitAt(i) + round;
        hash = (hash * prime) & 0xFFFFFFFFFFFFFFFF;
      }
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }

  String _newSalt(String email) {
    final seed = '${DateTime.now().microsecondsSinceEpoch}::$email';
    var hash = 0xcbf29ce484222325;
    const prime = 0x100000001b3;
    for (var i = 0; i < seed.length; i++) {
      hash ^= seed.codeUnitAt(i);
      hash = (hash * prime) & 0xFFFFFFFFFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }

  // ------------------------------------------------------------------
  // Local storage helpers.
  // ------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> _readLocalList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> _writeLocalList(
      String key, List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }

  int _nextId(List<Map<String, dynamic>> items) {
    var maxId = 0;
    for (final item in items) {
      final id = item['id'];
      if (id is int && id > maxId) maxId = id;
    }
    return maxId + 1;
  }

  Future<void> _setLocalSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _tokenKey, 'local-session-${_hashPassword(email, 'session')}');
  }

  Future<Map<String, dynamic>> _localRegister(
      String email, String password, String name) async {
    if (email.isEmpty) {
      throw Exception('Please enter an email address.');
    }
    if (password.isEmpty) {
      throw Exception('Please enter a password.');
    }
    final prefs = await SharedPreferences.getInstance();
    final existingEmail = prefs.getString(_localEmailKey);
    if (existingEmail != null && existingEmail.isNotEmpty) {
      throw Exception(
          'An offline account already exists on this phone ($existingEmail). '
          'Sign in with it, or clear the app data to create a new one.');
    }
    final salt = _newSalt(email);
    final hash = _hashPassword(password, salt);
    await prefs.setString(_localEmailKey, email);
    await prefs.setString(_localHashKey, hash);
    await prefs.setString(_localSaltKey, salt);
    await prefs.setString(_localNameKey, name);
    await _setLocalSession(email);
    return {
      'email': email,
      'full_name': name,
      'mode': 'offline',
    };
  }

  Future<void> _localLogin(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString(_localEmailKey);
    final storedHash = prefs.getString(_localHashKey);
    final storedSalt = prefs.getString(_localSaltKey);
    if (storedEmail == null ||
        storedEmail.isEmpty ||
        storedHash == null ||
        storedSalt == null) {
      throw Exception(
          'No offline account on this phone yet. Tap "Create owner account" first.');
    }
    if (storedEmail.toLowerCase() != email.toLowerCase() ||
        _hashPassword(password, storedSalt) != storedHash) {
      throw Exception('Incorrect email or password (offline account).');
    }
    await _setLocalSession(email);
  }

  Future<Map<String, dynamic>> _localDashboard() async {
    final projects = await _readLocalList(_localProjectsKey);
    final tasks = await _readLocalList(_localTasksKey);
    final leads = await _readLocalList(_localLeadsKey);
    var activeTasks = 0;
    var completedTasks = 0;
    for (final task in tasks) {
      final status = (task['status'] ?? '').toString();
      if (status == 'completed' || status == 'approved') {
        completedTasks++;
      } else {
        activeTasks++;
      }
    }
    return {
      'total_projects': projects.length,
      'active_tasks': activeTasks,
      'completed_tasks': completedTasks,
      'total_customers': leads.length,
      'total_leads': leads.length,
      'revenue': 0,
      'expenses': 0,
      'profit': 0,
      'mode': 'offline',
    };
  }

  // ------------------------------------------------------------------
  // Health / auth.
  // ------------------------------------------------------------------
  Future<Map<String, dynamic>> health() async {
    try {
      final res = await http
          .get(Uri.parse('${await baseUrl}/health'))
          .timeout(const Duration(seconds: 8));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return {'status': 'local', 'mode': 'offline'};
      }
      rethrow;
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/auth/register'),
            headers: await _headers,
            body: jsonEncode(
                {'email': email, 'password': password, 'full_name': name}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 201) throw Exception(_error(res));
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, data['access_token'] as String);
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        await _localRegister(email, password, name);
        return;
      }
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/auth/login'),
            headers: await _headers,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception(_error(res));
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, data['access_token'] as String);
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        await _localLogin(email, password);
        return;
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Sends a message to the Master AI Agent.
  /// Throws with the backend's exact message when Ollama is unreachable
  /// (HTTP 503) — the app shows that error, never a fake reply.
  /// In local (offline) mode there is no AI at all, so this returns an
  /// honest message with the setup steps instead of inventing a reply.
  Future<Map<String, dynamic>> chat(String message,
      {int? conversationId}) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/chat'),
            headers: await _headers,
            body: jsonEncode(
                {'message': message, 'conversation_id': conversationId}),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception(_error(res));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return {
          'reply': 'AI chat needs the backend and Ollama — this phone is '
              'in offline mode, so there is no AI reply here.\n\n'
              'To enable AI chat:\n'
              '1. On a computer, run the backend: cd backend && uvicorn main:app\n'
              '2. Install and start Ollama: ollama pull llama3.1 && ollama serve\n'
              '3. In this app, go to Settings and set the API base URL to '
              'your computer address (for example http://192.168.1.10:8000 '
              'or your Tailscale IP).\n'
              '4. Sign in again and open AI Chat.',
          'conversation_id': conversationId,
          'mode': 'offline',
        };
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> dashboard() async {
    try {
      final res = await http
          .get(
            Uri.parse('${await baseUrl}/dashboard'),
            headers: await _headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception(_error(res));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return _localDashboard();
      }
      rethrow;
    }
  }

  Future<List<dynamic>> listProjects() async {
    try {
      return await _getList('/projects');
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return _readLocalList(_localProjectsKey);
      }
      rethrow;
    }
  }

  Future<List<dynamic>> listLeads() async {
    try {
      return await _getList('/leads');
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return _readLocalList(_localLeadsKey);
      }
      rethrow;
    }
  }

  Future<List<dynamic>> listTasks() async {
    try {
      return await _getList('/tasks');
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return _readLocalList(_localTasksKey);
      }
      rethrow;
    }
  }

  Future<List<dynamic>> listLogs() async {
    try {
      return await _getList('/logs');
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        return _readLocalList(_localLogsKey);
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createProject(String name, String type) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/projects'),
            headers: await _headers,
            body: jsonEncode({'name': name, 'type': type}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 201) throw Exception(_error(res));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        final items = await _readLocalList(_localProjectsKey);
        final project = <String, dynamic>{
          'id': _nextId(items),
          'name': name,
          'type': type,
          'status': 'active',
          'created_at': DateTime.now().toIso8601String(),
        };
        items.add(project);
        await _writeLocalList(_localProjectsKey, items);
        return project;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createTaskVia(
      String title, bool requiresApproval) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/tasks'),
            headers: await _headers,
            body: jsonEncode(
                {'title': title, 'requires_approval': requiresApproval}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 201) throw Exception(_error(res));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        final items = await _readLocalList(_localTasksKey);
        final task = <String, dynamic>{
          'id': _nextId(items),
          'title': title,
          'status': requiresApproval ? 'awaiting_approval' : 'pending',
          'requires_approval': requiresApproval,
          'created_at': DateTime.now().toIso8601String(),
        };
        items.add(task);
        await _writeLocalList(_localTasksKey, items);
        return task;
      }
      rethrow;
    }
  }

  Future<void> approveTask(int taskId) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/tasks/$taskId/approve'),
            headers: await _headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception(_error(res));
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        final items = await _readLocalList(_localTasksKey);
        final index = items.indexWhere((t) => t['id'] == taskId);
        if (index == -1) {
          throw Exception('Task not found in local storage.');
        }
        items[index]['status'] = 'approved';
        await _writeLocalList(_localTasksKey, items);
        return;
      }
      rethrow;
    }
  }

  Future<void> rejectTask(int taskId) async {
    try {
      final res = await http
          .post(
            Uri.parse('${await baseUrl}/tasks/$taskId/reject'),
            headers: await _headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception(_error(res));
    } catch (e) {
      if (_isConnectionError(e)) {
        _enterLocalMode();
        final items = await _readLocalList(_localTasksKey);
        final index = items.indexWhere((t) => t['id'] == taskId);
        if (index == -1) {
          throw Exception('Task not found in local storage.');
        }
        items[index]['status'] = 'rejected';
        await _writeLocalList(_localTasksKey, items);
        return;
      }
      rethrow;
    }
  }

  Future<List<dynamic>> _getList(String path) async {
    final res = await http
        .get(
          Uri.parse('${await baseUrl}$path'),
          headers: await _headers,
        )
        .timeout(const Duration(seconds: 10));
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
