import 'dart:convert';
import 'package:datamarketfrontend/users/users_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../api/api_client.dart';

class OtpVerifyPage extends StatefulWidget {
  final String email;

  const OtpVerifyPage({super.key, required this.email});

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {
  final _otpC = TextEditingController();
  bool _loading = false;

  final _api = ApiClient.instance;

 Future<void> _verify() async {
  setState(() => _loading = true);

  try {
    final res = await http.post(
      Uri.parse('${ApiClient.baseUrl}/api/auth/register/verify'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': widget.email,
        'code': _otpC.text.trim(),
      }),
    );

    // ✅ anggap semua 2xx = sukses
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('status: ${res.statusCode} body: ${res.body}');
    }

    final data = jsonDecode(res.body);

    // Response-mu sebelumnya seperti ini:
    // { "success": true, "data": { "message": "...", "accessToken": "...", ... } }
    dynamic payload = data;
    if (data is Map && data['data'] is Map) {
      payload = data['data'];
    }

    final token = payload['accessToken'];

    if (token == null) {
      throw Exception('accessToken tidak ditemukan di response: $data');
    }

    _api.accessToken = token.toString();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Akun berhasil diverifikasi')),
    );

    // ✅ langsung pindah ke UsersPage
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const UsersPage()),
      (_) => false,
    );
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Verifikasi gagal: $e')),
    );
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi OTP')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Masukkan kode OTP yang dikirim ke\n${widget.email}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _otpC,
              decoration: const InputDecoration(
                labelText: 'Kode OTP',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _verify,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Verifikasi'),
            ),
          ],
        ),
      ),
    );
  }
}
