import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';

class RecoverAccount extends StatefulWidget {
  const RecoverAccount({super.key});

  @override
  State<RecoverAccount> createState() => _RecoverAccountState();
}

class _RecoverAccountState extends State<RecoverAccount> {
  final passwordController = TextEditingController();
  final verifPasswordController = TextEditingController();

  bool _obscureText = true;
  bool allFieldsCompletedError = false;
  bool _obscureVerifPassword = true;
  bool passwordError = false;

  bool verifPasswordError = false;

  String credentialsError = '';

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('RecoverAccount'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Image.asset('assets/images/Logo5.png', scale: 3),
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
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
                    passwordError = passwordController.text.isEmpty;
                    verifPasswordError =
                        (verifPasswordController.text !=
                            passwordController.text) ||
                        verifPasswordController.text.isEmpty;
                  });

                  final camposValidos = !passwordError && !verifPasswordError;

                  if (camposValidos) {
                    String contrasena = passwordController.text.trim();
                  } else {}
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
