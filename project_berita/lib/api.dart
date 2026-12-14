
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

    final host = !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android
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

  // TAHAP 1, 2, DAN 3
  // Search, Filter Kategori, dan Sorting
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
    String password,
  ) async {
    final r = await request(
      'POST',
      'login',
      body: {
        'email': email,
        'password': password,
      },
    );

    user = Map<String, dynamic>.from(r['user'] as Map);
    token = r['token'] as String;
  }

  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await request(
      'POST',
      'register',
      body: {
        'name': name,
        'email': email,
        'password': password,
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
}

final api = Api();
