import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/l10n/app_localizations.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/my_event.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class StudentEvents extends StatefulWidget {
  const StudentEvents({super.key});

  @override
  State<StudentEvents> createState() => _StudentEventsState();
}

class _StudentEventsState extends State<StudentEvents> {
  String? token;
  List<dynamic> events = [];
  int numEvents = 0;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _removeEvent(int idEvento) {
    setState(() {
      events.removeWhere((e) => e['evento_id'] == idEvento);
    });
  }

  Future<void> _loadEvents() async {
    token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/loadEvents');

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {
          events = jsonData['events'] ?? [];
          numEvents = events.length;
        });
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error al cargar eventos');
      }
    } catch (e) {
      debugPrint('Error en loadEventss: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(AppLocalizations.of(context)!.drawerTitle2),
      ),
      body: events.isEmpty
          ? const Center(child: Text('No hay eventos'))
          : Column(
              //crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                numEvents == 0
                    ? Padding(
                        padding: const EdgeInsets.only(
                          top: 16,
                          left: 16,
                          right: 16,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.noEventsTitle,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(
                          top: 16,
                          left: 16,
                          right: 16,
                        ),
                        child: Text(AppLocalizations.of(context)!.eventsTitle),
                      ),
                Expanded(
                  child: ListView.builder(
                    itemCount: events.length + 1,
                    itemBuilder: (context, index) {
                      if (index < events.length) {
                        final n = events[index];
                        DateTime? dt;
                        if (n['fecha_evento'] != null) {
                          dt = DateTime.tryParse(n['fecha_evento']);
                        }
                        TimeOfDay? time;
                        if (n['hora'] != null) {
                          final parts = n['hora'].toString().split(':');
                          if (parts.length >= 2) {
                            time = TimeOfDay(
                              hour: int.parse(parts[0]),
                              minute: int.parse(parts[1]),
                            );
                          }
                        }
                        return Event(
                          idEvent: n['evento_id'],
                          title: n['nombre'] ?? '',
                          date: dt,
                          hour: time,
                          place: n['lugar'],
                          onDeleted: _removeEvent, // 👈 CLAVE
                        );
                      }

                      // Footer or end of list
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),

      drawer: Builder(
        builder: (context) {
          return StudentDrawer();
        },
      ),
    );
  }
}
