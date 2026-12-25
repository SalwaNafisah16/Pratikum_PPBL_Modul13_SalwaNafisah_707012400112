import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/user.dart';
import 'local_db.dart';

class ApiException implements Exception {
  ApiException(this.message, this.statusCode);
  final String message;
  final int statusCode;
  @override
  String toString() => message;
}

class ApiService {
  ApiService({LocalDb? db, http.Client? client})
    : db = db ?? LocalDb.instance,
      client = client ?? http.Client();
  final LocalDb db;
  final http.Client client;
  Uri _url(String route) => Uri.parse('${ApiConfig.baseUrl}$route');
  Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = <String, String>{'Accept': 'application/json'};
    if (auth) {
      final token = await db.getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  dynamic _decode(http.Response r) {
    dynamic data;
    try {
      data = r.body.isEmpty ? null : jsonDecode(r.body);
    } catch (_) {
      data = null;
    }
    if (r.statusCode >= 200 && r.statusCode < 300) return data;
    var message = 'Terjadi kesalahan (HTTP ${r.statusCode})';
    if (data is Map && data['errors'] is Map) {
      final errors = data['errors'] as Map;
      message = errors.values
          .map((v) => v is List && v.isNotEmpty ? '${v.first}' : '$v')
          .join('\n');
    } else if (data is Map && data['message'] != null) {
      message = '${data['message']}';
    }
    if (r.statusCode == 401 && message == 'Unauthenticated.') {
      message = 'Sesi login tidak valid. Silakan login kembali.';
    }
    throw ApiException(message, r.statusCode);
  }

  Future<dynamic> _request(Future<http.Response> Function() send) async {
    try {
      return _decode(await send().timeout(const Duration(seconds: 15)));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke ${ApiConfig.baseUrl}. Periksa server dan jaringan.',
        0,
      );
    }
  }

  dynamic _payload(dynamic d) => d is Map && d['data'] != null ? d['data'] : d;
  List<dynamic> _list(dynamic d) {
    final p = _payload(d);
    return p is List
        ? p
        : (p is Map && p['data'] is List ? p['data'] as List : const []);
  }

  Future<void> register(String name, String email, String password) async {
    await _request(
      () async => client.post(
        _url('/auth/register'),
        headers: {...await _headers(), 'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ),
    );
  }

  Future<User> login(String email, String password) async {
    final d = _payload(
      await _request(
        () async => client.post(
          _url('/auth/login'),
          headers: {...await _headers(), 'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        ),
      ),
    );
    if (d is! Map) throw ApiException('Respons login tidak sesuai format.', 0);
    final token = d['access_token'] ?? d['token'];
    final userData = d['user'];
    if (token == null || userData is! Map<String, dynamic>) {
      throw ApiException('Respons login tidak berisi token dan pengguna.', 0);
    }
    final user = User.fromJson(userData);
    await db.saveSession('$token', user);
    return user;
  }

  Future<void> logout() async {
    try {
      await _request(
        () async => client.post(
          _url('/auth/logout'),
          headers: await _headers(auth: true),
        ),
      );
    } finally {
      await db.clearSession();
    }
  }

  Future<List<Book>> fetchBooks() async => _list(
    await _request(
      () async => client.get(_url('/books'), headers: await _headers()),
    ),
  ).whereType<Map<String, dynamic>>().map(Book.fromJson).toList();
  Future<Book> fetchBook(int id) async {
    final d = _payload(
      await _request(
        () async => client.get(_url('/books/$id'), headers: await _headers()),
      ),
    );
    return Book.fromJson(d as Map<String, dynamic>);
  }

  Future<List<Loan>> fetchLoans() async => _list(
    await _request(
      () async =>
          client.get(_url('/loans'), headers: await _headers(auth: true)),
    ),
  ).whereType<Map<String, dynamic>>().map(Loan.fromJson).toList();

  Future<Book> saveBook({
    int? id,
    required Map<String, String> fields,
    String? filePath,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      _url(id == null ? '/books' : '/books/$id'),
    );
    req.headers.addAll(await _headers(auth: true));
    req.fields.addAll(fields);
    if (id != null) req.fields['_method'] = 'PATCH';
    if (filePath != null) {
      req.files.add(await http.MultipartFile.fromPath('cover', filePath));
    }
    try {
      final streamed = await client
          .send(req)
          .timeout(const Duration(seconds: 30));
      final response = http.Response.fromStream(streamed);
      final data = _payload(_decode(await response));
      return Book.fromJson(data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Gagal mengirim sampul. Periksa koneksi dan file.', 0);
    }
  }

  Future<void> deleteBook(int id) async {
    await _request(
      () async => client.delete(
        _url('/books/$id'),
        headers: await _headers(auth: true),
      ),
    );
  }

  Future<void> borrow(int bookId) async {
    await _request(
      () async => client.post(
        _url('/loans'),
        headers: {
          ...await _headers(auth: true),
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'book_id': bookId,
          'tanggal_pinjam': DateTime.now().toIso8601String().substring(0, 10),
          'status': 'Dipinjam',
        }),
      ),
    );
  }

  Future<void> returnLoan(int id) async {
    await _request(
      () async => client.patch(
        _url('/loans/$id'),
        headers: {
          ...await _headers(auth: true),
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'status': 'Dikembalikan',
          'tanggal_kembali': DateTime.now().toIso8601String().substring(0, 10),
        }),
      ),
    );
  }

  Future<void> deleteLoan(int id) async {
    await _request(
      () async => client.delete(
        _url('/loans/$id'),
        headers: await _headers(auth: true),
      ),
    );
  }

  String coverUrl(Book b) =>
      b.coverUrl != null && b.coverUrl!.startsWith('http')
      ? b.coverUrl!
      : '${ApiConfig.baseUrl}/books/${b.id}/cover';
  Future<bool> validCover(String path) async {
    final ext = path.split('.').last.toLowerCase();
    return const {'jpg', 'jpeg', 'png'}.contains(ext) &&
        await File(path).length() <= 2 * 1024 * 1024;
  }
}
