
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

int number(Object? x) => int.tryParse('$x') ?? 0;

String str(Object? x) => x?.toString() ?? '';

class Api {
  static const customUrl = String.fromEnvironment('API_URL');

  static String get base {
    if (customUrl.isNotEmpty) return customUrl;

    final host =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? '10.0.2.2'
            : 'localhost';

    return 'http://$host:8000/newshub_api/index.php';
  }

  String? token;
  Json? user;

  String get role => str(user?['role']);

  bool get member => role == 'member';

  bool get admin => role == 'admin';

  Future<Json> request(
    String method,
    String action, {
    int? id,
    Json? body,
    Map<String, String>? params,
  }) async {
    final uri = Uri.parse(base).replace(
      queryParameters: {
        ...?params,
        'action': action,
        if (id != null) 'id': '$id',
      },
    );

    final req = http.Request(method, uri);

    req.headers['Accept'] = 'application/json';

    if (token != null) {
      req.headers['X-Auth-Token'] = token!;
    }

    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }

    final res = await (() async =>
        http.Response.fromStream(await req.send()))()
        .timeout(const Duration(seconds: 15));

    final dynamic decoded;

    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw Exception(
        'Respons bukan JSON. Periksa URL dan PHP.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Respons tidak valid');
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'HTTP ${res.statusCode}: ${decoded['message']}',
      );
    }

    return decoded;
  }

  Future<List<Json>> list(
    String action, {
    int? id,
    Map<String, String>? params,
  }) async {
    final r = await request(
      'GET',
      action,
      id: id,
      params: params,
    );

    return (r['data'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<List<Json>> searchArticles(
    String keyword, {
    int categoryId = 0,
    String sort = 'newest',
  }) async {
    return list(
      'articles',
      params: {
        'search': keyword.trim(),
        'category_id': '$categoryId',
        'sort': sort,
      },
    );
  }

  Future<Json> getArticles({
    String search = '',
    int categoryId = 0,
    String sort = 'newest',
    int page = 1,
    int limit = 2,
  }) async {
    return request(
      'GET',
      'articles',
      params: {
        'search': search.trim(),
        'category_id': '$categoryId',
        'sort': sort,
        'page': '$page',
        'limit': '$limit',
      },
    );
  }

  Future<Json> detail(int id) async {
    final r = await request(
      'GET',
      'articles',
      id: id,
    );

    return Map<String, dynamic>.from(r['data'] as Map);
  }

  Future<void> login(
    String email,
    String password, {
    String? confirmPassword,
  }) async {
    final r = await request(
      'POST',
      'login',
      body: {
        'email': email,
        'password': password,
        'confirm_password': ?confirmPassword,
      },
    );

    user = Map<String, dynamic>.from(r['user'] as Map);
    token = r['token'] as String;
  }

  Future<void> register(
    String name,
    String email,
    String password, {
    String? confirmPassword,
  }) async {
    await request(
      'POST',
      'register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'confirm_password': ?confirmPassword,
      },
    );
  }

  Future<void> logout() async {
    try {
      await request('POST', 'logout');
    } finally {
      token = null;
      user = null;
    }
  }

  // ==========================================
  // NOTIFIKASI AKTIVITAS
  // ==========================================

  Future<List<Json>> getNotifications([int? userId]) async {
    if (token == null) return [];
    return list('notifications');
  }

  Future<void> markNotificationsRead([int? userId]) async {
    if (token == null) return;
    await request('POST', 'notifications_read', body: {});
  }

  // ==========================================
  // RIWAYAT BERITA DIBACA
  // ==========================================

  Future<List<Json>> getHistory([int? userId]) async {
    if (token == null) return [];
    return list('history');
  }

  Future<void> addHistory(int userId, int articleId) async {
    if (token == null || userId <= 0 || articleId <= 0) return;
    await request(
      'POST',
      'history_add',
      body: {'article_id': articleId},
    );
  }

  Future<void> clearHistory([int? userId]) async {
    if (token == null) return;
    await request('POST', 'history_clear', body: {});
  }

  // ==========================================
  // LAPORAN BERITA (ARTIKEL)
  // ==========================================

  Future<Json> reportArticle(
    int articleId,
    String reason, {
    String details = '',
  }) async {
    return request(
      'POST',
      'article_reports',
      body: {
        'article_id': articleId,
        'reason': reason,
        'details': details.trim(),
      },
    );
  }

  Future<Json> adminArticleReports({String status = 'all'}) async {
    final params = <String, String>{};
    if (status.isNotEmpty && status != 'all') {
      params['status'] = status;
    }

    return request(
      'GET',
      'admin_article_reports',
      params: params.isEmpty ? null : params,
    );
  }

  Future<Json> updateArticleReport(
    int reportId,
    String status, {
    String adminNote = '',
  }) async {
    return request(
      'PUT',
      'admin_article_reports',
      id: reportId,
      body: {
        'status': status,
        'admin_note': adminNote.trim(),
      },
    );
  }

  Future<Json> deleteArticleReport(int reportId) async {
    return request(
      'DELETE',
      'admin_article_reports',
      id: reportId,
    );
  }
}

final api = Api();
