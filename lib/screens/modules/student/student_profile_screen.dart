import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/interest.dart';
import 'package:flutter/material.dart';

class StudentProfile extends StatefulWidget {
  const StudentProfile({super.key});

  @override
  State<StudentProfile> createState() => _StudentProfileState();
}

class _StudentProfileState extends State<StudentProfile> {
  final String studentImagePath = 'assets/images/sheldonCooper.jpeg';

  @override
  Widget build(BuildContext context) {
    String studentName = 'Sheldon Cooper';
    String studentId = '2025630000';
    final List<String> data = [
      'Sis',
      'Non',
      'EjemploDemasiadoLargoParaVerQuePasa',
      'OtroEjemplo',
      'AsiQuedaGod',
    ];
    return Scaffold(
      appBar: AppBar(title: Text('')),

      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text('Perfil', style: TextStyle(fontSize: 22))],
          ),
          SizedBox(height: 20),
          CircleAvatar(
            radius: 60,
            backgroundImage: AssetImage(studentImagePath),
          ),
          SizedBox(height: 10),
          Text(studentName, style: TextStyle(fontSize: 16)),
          Text(
            studentId,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Divider(indent: 20, endIndent: 20),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text('Tus intereses')],
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 20,
            children: List.generate(
              data.length,
              (i) => Container(
                width: 100, // Ajustas esto
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: Interest(interest: data[i]),
              ),
            ),
          ),
        ],
      ),

      drawer: StudentDrawer(),
    );
  }
}
