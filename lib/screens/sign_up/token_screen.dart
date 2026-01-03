import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

enum TokenTipo { activacion, recuperacion }

/// ================= RESULTADO DE VALIDACIÓN =================
class TokenValidationResult {
  final bool success;
  final String? resetToken;
  final String? error;

  TokenValidationResult({required this.success, this.resetToken, this.error});
}

/// ================= TOKEN SCREEN =================
class TokenScreen extends StatefulWidget {
  final String email;
  final String contrasena;
  final TokenTipo tipo;

  const TokenScreen({
    super.key,
    required this.email,
    required this.contrasena,
    required this.tipo,
  });

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen> {
  final tokenController = TextEditingController();
  bool tokenError = false;
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final tipo = widget.tipo;

    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.primary, elevation: 0),
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            SizedBox(
              height: 100,
              child: Image.asset('assets/images/verification.png'),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text.rich(
                TextSpan(
                  text: 'Introduce el código de verificación que enviamos a ',
                  style: const TextStyle(fontSize: 16),
                  children: [
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: tokenController,
                decoration: InputDecoration(
                  hintText: 'Ej. X0LPW9',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : _onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Confirmar',
                          style: TextStyle(color: Colors.black),
                        ),
                ),
              ),
            ),
            if (tokenError)
              const Text(
                'Token no válido o expirado',
                style: TextStyle(color: Colors.red),
              ),
            const Spacer(),
            const Text('v.1.0'),
          ],
        ),
      ),
    );
  }

  /// ================= HANDLER =================
  Future<void> _onConfirm() async {
    setState(() {
      tokenError = false;
      loading = true;
    });

    final result = await verificarToken(
      widget.email,
      tokenController.text.trim(),
    );

    setState(() => loading = false);

    if (!result.success) {
      setState(() => tokenError = true);
      return;
    }

    /// 🔹 ACTIVACIÓN DE CUENTA
    if (widget.tipo == TokenTipo.activacion) {
      Navigator.pushNamed(
        context,
        '/userInfo',
        arguments: {
          'email': widget.email,
          'contrasena': widget.contrasena,
          'tipo': widget.tipo,
        },
      );
      return;
    }

    /// 🔹 RECUPERACIÓN DE CONTRASEÑA
    if (widget.tipo == TokenTipo.recuperacion && result.resetToken != null) {
      Navigator.pushNamed(
        context,
        '/recoverAccount',
        arguments: {'resetToken': result.resetToken},
      );
    }
  }
}

/// ================= API CALL =================
Future<TokenValidationResult> verificarToken(
  String correo,
  String token,
) async {
  final url = Uri.parse('http://10.0.2.2:5000/validar_token');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'token': token}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      // 🔐 Caso recuperación (JWT corto)
      if (data.containsKey('reset_token')) {
        return TokenValidationResult(
          success: true,
          resetToken: data['reset_token'],
        );
      }

      // ✅ Caso activación
      return TokenValidationResult(success: true);
    }

    return TokenValidationResult(success: false, error: data['error']);
  } catch (_) {
    return TokenValidationResult(success: false, error: 'Error de conexión');
  }
}
