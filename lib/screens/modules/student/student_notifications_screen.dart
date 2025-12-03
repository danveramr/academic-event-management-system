import 'package:flutter/material.dart';
import 'package:event_zone/widgets/notification.dart';

class StudentNotifications extends StatefulWidget {
  const StudentNotifications({super.key});

  @override
  State<StudentNotifications> createState() => _StudentNotificationsState();
}

class _StudentNotificationsState extends State<StudentNotifications> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notificaciones')),
      body: ListView(
        children: [
          Notification2(),
          Notification2(),
          Notification2(),
          Notification2(),
          Divider(),
          Column(
            children: [
              InkWell(
                onTap: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [Icon(Icons.arrow_drop_down), Text('Mostrar más')],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
