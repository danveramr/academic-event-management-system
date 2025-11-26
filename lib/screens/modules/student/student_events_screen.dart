import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/my_event.dart';
import 'package:flutter/material.dart';

class StudentEvents extends StatefulWidget {
  const StudentEvents({super.key});

  @override
  State<StudentEvents> createState() => _StudentEventsState();
}

class _StudentEventsState extends State<StudentEvents> {
  @override
  Widget build(BuildContext context) {
    int numEvents = 1;
    return Scaffold(
      appBar: AppBar(title: Text('')),
      body: Column(
        children: [
          Center(
            child: numEvents == 0
                ? Text(
                    'No tienes eventos disponibles :(',
                    style: TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  )
                : Text(
                    '¡Disfruta de tus próximos eventos!',
                    style: TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
          ),
          Event(),
          Event(),
        ],
      ),
      drawer: StudentDrawer(),
    );
  }
}
