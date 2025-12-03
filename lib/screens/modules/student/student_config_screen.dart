import 'package:event_zone/screens/settings_screen.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';

class StudentConfig extends StatefulWidget {
  const StudentConfig({super.key});

  @override
  State<StudentConfig> createState() => _StudentConfigState();
}

class _StudentConfigState extends State<StudentConfig> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('[En construcción]', style: TextStyle(fontSize: 32)),
            Image.asset('assets/images/underConstruction.jpg'),
          ],
        ),
      ),
      drawer: StudentDrawer(),
    );
  }
}
