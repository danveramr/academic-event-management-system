import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/sign_up/credentials_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

enum TokenTipo { activacion, recuperacion }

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

  @override
  Widget build(BuildContext context) {
    final TokenTipo tipo = widget.tipo;
    return Scaffold(
      appBar: AppBar(title: Text(''), backgroundColor: AppColors.primary),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 100,
              child: Image.asset('assets/images/verification.png'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Introduce el código de verificación que enviamos a ',
                    style: TextStyle(fontSize: 16, color: Colors.black),
                    children: [
                      TextSpan(
                        text: widget.email,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ), // Aquí va bold
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: tokenController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: 'Ej. X0LPW9',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    bool validToken = await verificarToken(
                      widget.email,
                      tokenController.text,
                    );

                    if (validToken) {
                      if (tipo == TokenTipo.activacion) {
                        Navigator.pushNamed(
                          context,
                          '/userInfo',
                          arguments: {
                            'email': widget.email,
                            'contrasena': widget.contrasena,
                            'tipo': tipo,
                          },
                        );
                      } else {
                        Navigator.pushNamed(context, '/recoverAccount');
                      }
                    } else {
                      setState(() {
                        tokenError = true;
                      });
                    }
                  },
                  style: ButtonStyle(
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          5,
                        ), // o el radio que quieras
                      ),
                    ),
                    backgroundColor: WidgetStateProperty.all(AppColors.button),
                  ),
                  child: Text(
                    'Confirmar',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: tokenError,
              child: Text(
                'Token no válido, intente nuevamente',
                style: TextStyle(color: Colors.red),
              ),
            ),
            Spacer(),
            Center(child: Text('v.1.0')),
          ],
        ),
      ),
      backgroundColor: AppColors.primary,
    );
  }
}

Future<bool> verificarToken(String correo, String token) async {
  final url = Uri.parse('http://10.0.2.2:5000/validar_token');

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'correo': correo, 'token': token}),
  );

  if (response.statusCode == 200) {
    return true;
  } else {
    return false;
  }
}
