import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'home.dart';

const String baseUrl = 'http://localhost/whatsapp_api';
Map<String, dynamic>? currentUser;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  String error = '';
  bool loading = false;

  Future<void> login() async {
    setState(() { loading = true; error = ''; });
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: {'phone': phoneCtrl.text.trim(), 'password': passCtrl.text},
      );
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        currentUser = Map<String, dynamic>.from(data);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Home()),
        );
        return;
      }
      setState(() { error = data['message']?.toString() ?? 'Login failed'; });
    } catch (e) {
      setState(() { error = 'Error: $e'; });
    }
    setState(() { loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp Login')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: loading ? null : login,
                  child: Text(loading ? 'Please wait...' : 'Login'),
                ),
                const SizedBox(height: 16),
                Text(error, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}