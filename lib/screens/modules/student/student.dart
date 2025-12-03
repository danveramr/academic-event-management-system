import 'package:event_zone/core/colors.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/event_card.dart';
import 'package:event_zone/widgets/searchbar.dart';
import 'package:flutter/material.dart';

class StudentModule extends StatefulWidget {
  const StudentModule({super.key});

  @override
  State<StudentModule> createState() => _StudentModuleState();
}

class _StudentModuleState extends State<StudentModule> {
  final int _selectedIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('¡Próximos Eventos!'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/studentNotifications');
            },
            icon: notificationIconWithBadge(),
          ),
        ],
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/fondoESCOM.jpeg'),
            fit: BoxFit.cover,
          ),
        ),
        child: ListView(
          children: [
            SearchBar2(),

            EventCard(),
            EventCard(),
            EventCard(),
            EventCard(),
          ],
        ),
      ),
      drawer: StudentDrawer(),
    );
  }
}

Widget notificationIconWithBadge() {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.notifications, size: 26),
      Positioned(
        right: -2,
        top: -2,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
          child: const Text(
            '3', // Aquí puedes poner el número o dejarlo vacío para solo el punto
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ],
  );
}
