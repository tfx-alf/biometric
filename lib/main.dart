// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const BiometricLoginScreen(),
    );
  }
}

class BiometricLoginScreen extends StatefulWidget {
  const BiometricLoginScreen({super.key});

  @override
  _BiometricLoginScreenState createState() => _BiometricLoginScreenState();
}

class _BiometricLoginScreenState extends State<BiometricLoginScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;

  Future<void> _authenticate() async {
    try {
      final bool isAuthenticated = await auth.authenticate(
        localizedReason: 'Please authenticate to access your account',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      log('Authentication result: $isAuthenticated');
      setState(() {
        _isAuthenticated = isAuthenticated;
      });
    } on PlatformException catch (e) {
      log('Authentication error: $e');

      String errorMessage = 'Authentication error: ${e.message}';
      if (e.code == 'LockedOut') {
        errorMessage =
        'Terlalu banyak percobaan gagal. Coba lagi dalam 30 detik.';
      } else if (e.code == 'PermanentlyLockedOut') {
        errorMessage =
        'Perangkat terkunci permanen. Harap kunci dan buka kunci perangkat Anda.';
      }

      if (mounted) {
        _tampilkanErrorDialog(context, errorMessage); // <-- PANGGIL DIALOG BARU
      }
    } catch (e) {
      log('Authentication error: $e');
      if (mounted) {
        _tampilkanErrorDialog(context, 'Terjadi error tidak dikenal: $e');
      }
    }
  }

  Future<void> _tampilkanErrorDialog(
      BuildContext context, String message) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Otentikasi Gagal'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(message), // <-- TAMPILKAN PESAN ERROR DARI PARAMETER
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'), // <-- Tombol diubah
              onPressed: () {
                // Tutup dialog
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biometric Login')),
      body: Center(
        child: _isAuthenticated
            ? const Text('Welcome!', style: TextStyle(fontSize: 24))
            : ElevatedButton(
          onPressed: _authenticate,
          child: const Text('Login with Biometrics'),
        ),
      ),
    );
  }
}
