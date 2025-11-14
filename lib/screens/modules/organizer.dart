import 'package:flutter/material.dart';

class OrganizerModule extends StatefulWidget {
  const OrganizerModule({super.key});

  @override
  State<OrganizerModule> createState() => _OrganizerModuleState();
}

class _OrganizerModuleState extends State<OrganizerModule> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Center(child: Text('Organizer Module')),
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
