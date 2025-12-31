import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/sign_up/token_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ForgottenPassword extends StatefulWidget {
  const ForgottenPassword({super.key});

  @override
  State<ForgottenPassword> createState() => _ForgottenPasswordState();
}

class _ForgottenPasswordState extends State<ForgottenPassword> {
  final emailController = TextEditingController();

  Future<void> enviarToken(String correo) async {
    final tipo = TokenTipo.recuperacion;
    final url = Uri.parse('http://10.0.2.2:5000/enviar_token');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'tipo': tipo.name}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recuperar contraseña'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Image.asset('assets/images/Logo4.png', scale: 3),
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0),
            child: Column(
              children: [
                Text(
                  'Introduce el correo electrónico de la cuenta que deseas recuperar.',
                ),
                SizedBox(height: 10),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    hintText: 'example@alumno.ipn.mx',
                    labelText: 'Correo institucional',
                  ),
                ),
                SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      String email = emailController.text.trim();
                      enviarToken(email);
                      Navigator.pushNamed(
                        context,
                        '/token',
                        arguments: {
                          'email': email,
                          'contrasena': '',
                          'tipo': TokenTipo.recuperacion,
                        },
                      );
                    },
                    style: ButtonStyle(
                      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            5,
                          ), // o el radio que quieras
                        ),
                      ),
                      backgroundColor: WidgetStateProperty.all(
                        AppColors.button,
                      ),
                    ),
                    child: Text(
                      'Siguiente',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.primary,
    );
  }
}
