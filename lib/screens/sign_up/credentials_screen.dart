import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/sign_up/token_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final verifPasswordController = TextEditingController();

  bool emailError = false;
  bool formatEmailError = false;
  bool passwordError = false;
  bool verifPasswordError = false;
  bool allFieldsCompletedError = false;

  bool _obscureText = true;
  bool _obscureVerifPassword = true;

  final FocusNode emailFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    emailFocusNode.addListener(() {
      if (!emailFocusNode.hasFocus) {
        final email = emailController.text.trim();
        setState(() {
          formatEmailError = email.isNotEmpty && !esCorreoValido(email);
        });
      }
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    verifPasswordController.dispose();
    emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    late int? rol = emailController.text.isEmpty
        ? 0
        : emailController.text.contains("alumno")
        ? 1
        : 2;

    return Scaffold(
      appBar: AppBar(title: Text(''), backgroundColor: AppColors.primary),
      body: SafeArea(
        child: Column(
          children: [
            Center(
              child: Text('¡Comienza ahora!', style: TextStyle(fontSize: 24)),
            ),
            SizedBox(height: 5),
            Center(child: Image.asset('assets/images/Logo3.png', scale: 3)),
            SizedBox(height: 5),

            Padding(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 16.0,
                bottom: 5.0,
              ),
              child: TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Correo institucional',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                focusNode: emailFocusNode,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Visibility(
                  visible: rol != 0, // Solo visible si rol es 1 o 2
                  child: Text(
                    rol == 1
                        ? 'Correo asociado a cuenta de Estudiante'
                        : 'Correo asociado a cuenta de Organizador',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),

            /*Row(
              children: [
                Row(
                  children: [
                    Radio<int>(value: 1, groupValue: rol, onChanged: null),
                    Text("Alumno"),
                  ],
                ),
                Row(
                  children: [
                    Radio<int>(value: 2, groupValue: rol, onChanged: null),
                    Text("Organizador"),
                  ],
                ),
              ],
            ),*/
            Visibility(
              visible: formatEmailError,
              child: Text(
                'Ingrese un correo institucional válido',
                style: TextStyle(color: Colors.red),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                obscureText: _obscureText,
                controller: passwordController,

                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: 'Contraseña',
                  prefixIcon: passwordError
                      ? Icon(Icons.warning, color: Colors.red)
                      : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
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
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                obscureText: _obscureVerifPassword,
                controller: verifPasswordController,
                onChanged: (value) {
                  setState(() {
                    verifPasswordError = value != passwordController.text;
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: 'Confirmar contraseña',
                  prefixIcon: verifPasswordError
                      ? Icon(Icons.warning, color: Colors.red)
                      : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureVerifPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureVerifPassword = !_obscureVerifPassword;
                      });
                    },
                  ),
                ),
              ),
            ),
            Visibility(
              visible: allFieldsCompletedError,
              child: Text(
                'Por favor llene todos los campos',
                style: TextStyle(color: Colors.red),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      emailError = emailController.text.isEmpty;
                      passwordError = passwordController.text.isEmpty;
                      verifPasswordError =
                          (verifPasswordController.text !=
                              passwordController.text) ||
                          verifPasswordController.text.isEmpty;
                    });

                    final camposValidos =
                        !emailError &&
                        !passwordError &&
                        !verifPasswordError &&
                        !formatEmailError;

                    if (camposValidos) {
                      /*registrarUsuario(
                        correoUsuario,
                        boletaController.text,
                        nombreController.text,
                        aPController.text,
                        aMController.text,
                        contraAlumnoController.text,
                      );*/
                      String email = emailController.text;

                      enviarToken(email);

                      Navigator.pushNamed(
                        context,
                        '/token',
                        arguments: {
                          'email': emailController.text.trim(),
                          'contrasena': passwordController.text.trim(),
                          'tipo': TokenTipo.activacion,
                        },
                      );
                    } else {
                      print('Error con los campos');
                      allFieldsCompletedError = true;
                    }
                  },

                  style: ButtonStyle(
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    backgroundColor: WidgetStateProperty.all(AppColors.button),
                  ),
                  child: Text(
                    'Siguiente',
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

bool esCorreoValido(String email) {
  final regex = RegExp(r'^[a-z0-9._%+-]+@(alumno\.)?ipn\.mx$');
  return regex.hasMatch(email);
}

Future<void> enviarToken(String correo) async {
  final tipo = TokenTipo.activacion;
  final url = Uri.parse('http://10.0.2.2:5000/enviar_token');
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'correo': correo, 'tipo': tipo.name}),
  );
}
