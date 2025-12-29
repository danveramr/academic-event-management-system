import 'package:flutter/material.dart';

class MyWidget extends StatelessWidget {
  final String email;
  const MyWidget({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('')),
      body: Column(
        children: [
          Image.asset('assets/images/Logo4.png', scale: 3),
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Center(
              child: Text.rich(
                TextSpan(
                  text: 'Introduce el código de verificación que enviamos a ',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                  children: [
                    TextSpan(
                      text: email,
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
        ],
      ),
    );
  }
}
