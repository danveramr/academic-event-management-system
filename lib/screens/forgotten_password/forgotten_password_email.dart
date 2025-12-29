import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';

class ForgottenPassword extends StatelessWidget {
  const ForgottenPassword({super.key});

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
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    hintText: 'example@alumno.ipn.mx',
                    labelText: 'Nombre de usuario o correo institucional',
                  ),
                ),
                SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {},

                    //String correo = emailController.text.trim();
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
