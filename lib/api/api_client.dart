import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient._internal();

  /// Singleton
  static final ApiClient instance = ApiClient._internal();

  /// Ganti IP kalau backend pindah
  static const String baseUrl = 'http://10.190.0.166:3000';

  /// JWT access token setelah login
  String? accessToken;

  Uri _uri(String path, {Map<String, dynamic>? query}) {
    return Uri.parse('$baseUrl$path').replace(
      queryParameters: query?.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
    );
  }

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (withAuth && accessToken != null) {
      headers['Authorization'] = 'Bearer $accessToken';
    }
    return headers;
  }

  /// REGISTER: body { email, username, password, confirmPassword }
  Future<void> register({
    required String email,
    required String username,
    required String password,
  }) async {
    final res = await http.post(
      _uri('/api/auth/register'),
      headers: _headers(),
      body: jsonEncode({
        'email': email,
        'username': username,
        'password': password,
        'confirmPassword': password, // sementara sama, UI sudah cek
      }),
    );

    // anggap semua 2xx = sukses
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Register gagal (${res.statusCode}): ${res.body}');
    }

    // kalau perlu baca message:
    // final decoded = jsonDecode(res.body);
  }

  /// LOGIN: body { identifier, password }
  /// return: role user (Admin / Customer / dll)
   /// LOGIN: body { identifier, password }
  /// return: role user (Admin / Customer / dll)
  Future<String> login({
    required String identifier,
    required String password,
  }) async {
    final res = await http.post(
      _uri('/api/auth/login'),
      headers: _headers(),
      body: jsonEncode({
        'identifier': identifier,
        'password': password,
      }),
    );

    // backend kirim 201, jadi semua 2xx dianggap sukses
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Login gagal (${res.statusCode}): ${res.body}');
    }

    final decoded = jsonDecode(res.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Response login tidak dikenali: $decoded');
    }

    // Struktur:
    // {
    //   success: true,
    //   data: {
    //     message: 'Login berhasil',
    //     data: { role: 'Admin' },
    //     accessToken: '...',
    //     refreshToken: '...'
    //   }
    // }

    final root = decoded;
    final outerData = root['data'] as Map<String, dynamic>? ?? {};
    final inner = outerData['data'] as Map<String, dynamic>? ?? {};

    // ✅ token ada di data.accessToken
    final token = outerData['accessToken']?.toString();
    // ✅ role ada di data.data.role
    final role = inner['role']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception(
        'accessToken tidak ditemukan di response login: $decoded',
      );
    }
    if (role == null || role.isEmpty) {
      throw Exception('role tidak ditemukan di response login: $decoded');
    }

    // simpan token
    accessToken = token;

    // kembalikan role buat routing
    return role;
  }


  /// GET users (paginated)
  /// Backend kemungkinan balikin { success, data: { items, total, totalPages } }
  Future<List<dynamic>> getUsers({int page = 1, int limit = 10}) async {
    final res = await http.get(
      _uri('/api/users', query: {'page': page, 'limit': limit}),
      headers: _headers(withAuth: true),
    );

    if (res.statusCode != 200) {
      // coba ambil message yang rapi
      try {
        final body = jsonDecode(res.body);
        final msg = body is Map<String, dynamic>
            ? (body['message'] is Map
                ? (body['message']['message']?.toString() ??
                    body['message'].toString())
                : body['message']?.toString() ?? res.body)
            : res.body;
        throw Exception('Gagal load users (${res.statusCode}): $msg');
      } catch (_) {
        throw Exception('Gagal load users (${res.statusCode}): ${res.body}');
      }
    }

    final decoded = jsonDecode(res.body);

    dynamic payload = decoded;
    if (decoded is Map<String, dynamic>) {
      // kalau ada wrapper { success, data: {...} }
      payload = decoded['data'] ?? decoded;
    }

    // Bentuk umum: { items: [...], total: n, totalPages: m }
    if (payload is Map<String, dynamic> && payload['items'] is List) {
      return payload['items'] as List;
    }

    // fallback kalau langsung array
    if (payload is List) return payload;

    return [];
  }
}
