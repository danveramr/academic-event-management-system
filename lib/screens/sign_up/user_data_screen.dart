import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final boletaController = TextEditingController();

  bool nameError = false;
  bool apellidoPError = false;
  bool apellidoMError = false;
  bool boletaError = false;
  bool allFieldsCompletedError = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ingresa tus datos'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: nameController,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
              ],
              textCapitalization: TextCapitalization.words,

              decoration: InputDecoration(
                labelText: 'Nombre(s)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: nameError
                    ? Icon(Icons.warning, color: Colors.red)
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: apellidoPaternoController,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
              ],
              textCapitalization: TextCapitalization.words,

              decoration: InputDecoration(
                labelText: 'Apellido Paterno',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: apellidoPError
                    ? Icon(Icons.warning, color: Colors.red)
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: apellidoMaternoController,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
              ],
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Apellido Materno',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: apellidoMError
                    ? Icon(Icons.warning, color: Colors.red)
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: boletaController,

              keyboardType: TextInputType.number,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Boleta',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: boletaError
                    ? Icon(Icons.warning, color: Colors.red)
                    : null,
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
                    nameError = nameController.text.isEmpty;
                    apellidoPError = apellidoPaternoController.text.isEmpty;
                    apellidoMError = apellidoMaternoController.text.isEmpty;
                    boletaError = boletaController.text.isEmpty;
                  });

                  final validFields =
                      !nameError &&
                      !apellidoPError &&
                      !apellidoMError &&
                      !boletaError;

                  if (validFields) {
                    String nombre = nameController.text.trim();
                    String apellidoP = apellidoPaternoController.text.trim();
                    String apellidoM = apellidoMaternoController.text.trim();
                    String boleta = boletaController.text.trim();

                    int rol = widget.email.contains("alumno") ? 1 : 2;

                    registrarUsuario(
                      widget.email,
                      nombre,
                      apellidoP,
                      apellidoM,
                      widget.contrasena,
                      rol,
                      boleta,
                    );
                    Navigator.pushNamed(context, '/landingPage');
                  } else {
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
  int rol,
  String boleta,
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
      'rol': rol,
      'boleta': boleta,
    }),
  );
}
