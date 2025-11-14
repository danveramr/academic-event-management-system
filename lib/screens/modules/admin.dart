import 'package:flutter/material.dart';

class AdminModule extends StatefulWidget {
  const AdminModule({super.key});

  @override
  State<AdminModule> createState() => _AdminModuleState();
}

class _AdminModuleState extends State<AdminModule> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Center(child: Text('Admin Module')),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/landingPage');
            },
            child: Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
