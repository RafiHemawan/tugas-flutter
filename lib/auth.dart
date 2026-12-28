import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'api.dart' show base;
import 'main.dart';

const store = FlutterSecureStorage();

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthState();
}

class _AuthState extends State<AuthGate> {
  final form = GlobalKey<FormState>();
  final user = TextEditingController(text: 'emilys');
  final pass = TextEditingController(text: 'emilyspass');
  Map<String, dynamic>? profile;
  bool busy = true;

  @override
  void initState() {
    super.initState();
    check();
  }

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    super.dispose();
  }

  // Dashboard hanya tampil jika server menerima token.
  Future<void> check() async {
    try {
      final token = await store.read(key: 'token');
      if (token != null) {
        final r = await http.get(Uri.parse('$base/auth/me'), headers: {
          'Authorization': 'Bearer $token'
        }).timeout(const Duration(seconds: 10));
        debugPrint('GET /auth/me -> ${r.statusCode}');
        if (r.statusCode == 200) {
          profile = jsonDecode(r.body);
        } else if (r.statusCode == 401 || r.statusCode == 403) {
          await store.delete(key: 'token');
          if (mounted) snack(context, 'Sesi ditolak (${r.statusCode})');
        } else {
          if (mounted) snack(context, 'Server error ${r.statusCode}');
        }
      }
    } catch (_) {
      if (mounted) snack(context, 'Jaringan bermasalah');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> login() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final r = await http.post(Uri.parse('$base/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': user.text.trim(),
            'password': pass.text
          })).timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) {
        throw Exception('Login gagal (${r.statusCode})');
      }
      await store.write(key: 'token', value: jsonDecode(r.body)['accessToken']);
      await check();
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      snack(context, '$e');
    }
  }

  // Simulasi: DummyJSON tidak menyimpan akun baru.
  Future<void> register() async {
    if (!form.currentState!.validate()) return;
    try {
      final r = await http.post(Uri.parse('$base/users/add'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': user.text, 'password': pass.text}));
      if (mounted) snack(context, 'Register simulasi: ${r.statusCode}');
    } catch (_) {
      if (mounted) snack(context, 'Jaringan bermasalah');
    }
  }

  Future<void> logout() async {
    await store.delete(key: 'token');
    if (mounted) setState(() => profile = null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: Text(profile == null ? 'Login' : 'Dashboard')),
        body: busy
            ? const Center(child: CircularProgressIndicator())
            : profile != null
                ? Column(children: [
                    ListTile(
                        title: Text(
                            '${profile!['firstName']} ${profile!['lastName']}'),
                        subtitle: Text('${profile!['email']}')),
                    FilledButton(
                        onPressed: logout, child: const Text('Logout')),
                  ])
                : Form(
                    key: form,
                    child: ListView(children: [
                      TextFormField(
                          controller: user,
                          decoration:
                              const InputDecoration(labelText: 'Username'),
                          validator: (v) => v!.trim().length < 3
                              ? 'Minimal 3 karakter'
                              : null),
                      TextFormField(
                          controller: pass,
                          obscureText: true,
                          decoration:
                              const InputDecoration(labelText: 'Password'),
                          validator: (v) =>
                              v!.length < 6 ? 'Minimal 6 karakter' : null),
                      FilledButton(
                          onPressed: login, child: const Text('Login')),
                      TextButton(
                          onPressed: register, child: const Text('Register')),
                    ]),
                  ),
      );
}
