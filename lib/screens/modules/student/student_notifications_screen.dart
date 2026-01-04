import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:event_zone/widgets/notification.dart';
import 'package:http/http.dart' as http;

class StudentNotifications extends StatefulWidget {
  const StudentNotifications({super.key});

  @override
  State<StudentNotifications> createState() => _StudentNotificationsState();
}

class _StudentNotificationsState extends State<StudentNotifications> {
  String? token;
  List<dynamic> notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _markNotificationsAsRead();
  }

  Future<void> _loadNotifications() async {
    token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/loadNotifications');

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {
          notifications = jsonData['notifications'] ?? [];
        });
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error al cargar notificacion');
      }
    } catch (e) {
      debugPrint('Error en loadNotifications: $e');
    }
  }

  Future<void> _markNotificationsAsRead() async {
    token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/notifications/markAsRead');

      final response = await http.post(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error al marcar notificaciones como leidas');
      }
    } catch (e) {
      debugPrint('Error en markAsRead: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notificaciones'),
        backgroundColor: AppColors.primary,
      ),
      body: notifications.isEmpty
          ? const Center(child: Text('No hay notificaciones'))
          : ListView.builder(
              itemCount: notifications.length + 1,
              itemBuilder: (context, index) {
                if (index < notifications.length) {
                  final n = notifications[index];
                  DateTime? dt;
                  String? formattedDate;

                  if (n['created_at'] != null) {
                    dt = DateTime.tryParse(n['created_at']);
                    if (dt != null) {
                      formattedDate =
                          '${dt.day.toString().padLeft(2, '0')}/'
                          '${dt.month.toString().padLeft(2, '0')}/'
                          '${dt.year}';
                    }
                  }
                  return Notification2(
                    title: n['titulo'] ?? '',
                    description: n['descripcion'],
                    createdAt: dt,
                    formattedDate: formattedDate,
                  );
                }

                // Mostrar 'Mostrar más' al final
                return Column(
                  children: [
                    const Divider(),
                    InkWell(
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.arrow_drop_down),
                            SizedBox(width: 6),
                            Text('Mostrar más'),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
      backgroundColor: AppColors.primary,
    );
  }
}
