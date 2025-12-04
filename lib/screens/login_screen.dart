import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _obscureText = true;

  String credentialsError = '';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> loginUsuario(
    String correo,
    String contrasena,
  ) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:5000/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'contrasena': contrasena}),
    );

    if (response.statusCode == 200) {
      // Verifica que la respuesta sí sea JSON
      if (response.headers['content-type'] != null &&
          response.headers['content-type']!.contains('application/json')) {
        final data = jsonDecode(response.body);

        /*SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('rol', data['rol']);*/

        return {'success': true, 'rol': data['rol']};
      } else {
        return {
          'success': false,
          'mensaje': 'Respuesta no válida del servidor',
        };
      }
    } else {
      // Manejar error: intenta decodificar si es JSON, o devuelve mensaje por defecto
      try {
        final data = jsonDecode(response.body);
        return {'success': false, 'mensaje': data['mensaje']};
      } catch (e) {
        return {
          'success': false,
          'mensaje': 'Error en el servidor: ${response.statusCode}',
        };
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(''), backgroundColor: AppColors.primary),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    //Quitar esto después
                    Navigator.pushNamed(context, '/studentModule');
                  },
                  child: SizedBox(
                    width: double.infinity,
                    height: 200,
                    child: Image.asset('assets/images/Logo2.png'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      hintText: 'example@alumno.ipn.mx',
                      labelText: 'Nombre de usuario o correo institucional',
                    ),
                  ),
                ),
                //SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16.0,
                    right: 16.0,
                    top: 16.0,
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: _obscureText,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      labelText: 'Contraseña',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureText
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: TextButton(
                onPressed: () {},
                child: Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            Visibility(
              visible: credentialsError.isNotEmpty,
              child: Center(
                child: Text(
                  'Correo o contraseña no válidos',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    String correo = emailController.text.trim();
                    String contrasena = passwordController.text.trim();

                    final resultado = await loginUsuario(correo, contrasena);

                    if (resultado['success']) {
                      if (resultado['rol'] == 3) {
                        Navigator.pushNamed(context, '/adminModule');
                      } else if (resultado['rol'] == 1) {
                        Navigator.pushNamed(
                          context,
                          '/studentModule',
                          arguments: {
                            'correo': correo,
                            'selectedIndex':
                                1, // puedes cambiar este valor si quieres que arranque en otro tab
                          },
                        );
                      } else {
                        Navigator.pushNamed(context, '/organizerModule');
                      }
                    } else {
                      setState(() {
                        credentialsError = resultado['mensaje'];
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
                    'Iniciar sesión',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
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
