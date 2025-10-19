import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserDataScreen extends StatefulWidget {
  final String email;
  final String contrasena;
  const UserDataScreen({
    super.key,
    required this.email,
    required this.contrasena,
  });

  @override
  State<UserDataScreen> createState() => _UserDataScreen();
}

class _UserDataScreen extends State<UserDataScreen> {
  final nameController = TextEditingController();
  final apellidoMaternoController = TextEditingController();
  final apellidoPaternoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(''), backgroundColor: AppColors.primary),
      body: Column(
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: 'Nombre'),
          ),
          TextField(
            controller: apellidoPaternoController,
            decoration: InputDecoration(labelText: 'Apellido Paterno'),
          ),
          TextField(
            controller: apellidoMaternoController,
            decoration: InputDecoration(labelText: 'Apellido Materno'),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  String nombre = nameController.text.trim();
                  String apellidoP = apellidoPaternoController.text.trim();
                  String apellidoM = apellidoMaternoController.text.trim();
                  registrarUsuario(
                    widget.email,
                    nombre,
                    apellidoP,
                    apellidoM,
                    widget.contrasena,
                  );
                  Navigator.pushNamed(context, '/home');
                },

                style: ButtonStyle(
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  backgroundColor: WidgetStateProperty.all(AppColors.button),
                ),
                child: Text('Siguiente', style: TextStyle(color: Colors.black)),
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.primary,
    );
  }
}

Future<void> registrarUsuario(
  String correo,
  String nombre,
  String apellidoP,
  String apellidoM,
  String contrasena,
) async {
  final url = Uri.parse('http://10.0.2.2:5000/registrar_usuario');

  /*final response = */
  await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'correo': correo,
      'nombre': nombre,
      'apellidoP': apellidoP,
      'apellidoM': apellidoM,
      'contrasena': contrasena,
    }),
  );
}
