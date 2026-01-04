import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/l10n/app_localizations.dart';
import 'package:event_zone/screens/organizer/edit_event_screen.dart';
import 'package:event_zone/screens/organizer/view_event_screen.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OrganizerEvents extends StatefulWidget {
  const OrganizerEvents({super.key});

  @override
  State<OrganizerEvents> createState() => _OrganizerEventsState();
}

class _OrganizerEventsState extends State<OrganizerEvents> {
  String? token;
  List<dynamic> events = [];
  bool loading = true;

  Future<void> _fetchOrganizerEvents() async {
    token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/fetchOrganizerEvents');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {
          events = jsonData['events'] ?? [];
          loading = false;
        });
      } else if (response.statusCode == 401) {
        await SessionService.clear();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      } else {
        throw Exception('Error obteniendo eventos');
      }
    } catch (e) {
      debugPrint('Error: $e');
      setState(() {
        loading = false;
        events = [];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchOrganizerEvents();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: Text(l10n.drawerTitle7),
        backgroundColor: AppColors.primary,
      ),
      drawer: Builder(builder: (context) => StudentDrawer()),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : events.isEmpty
          ? Center(
              child: Text(
                l10n.noEventsTitle,
                style: const TextStyle(fontSize: 18),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16.0,
                  ),
                  child: Text('Tus eventos'),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            event['nombre'],
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            '${event['fecha']} • ${event['hora'].substring(0, 5)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min, // 👈 CLAVE

                            children: [
                              IconButton(
                                onPressed: () async {
                                  final result = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ViewEventScreen(event: event),
                                    ),
                                  );
                                  if (result == true && mounted) {
                                    _fetchOrganizerEvents(); // 👈 recarga eventos
                                  }
                                },
                                icon: Icon(Icons.visibility),
                              ),
                              IconButton(
                                onPressed: () async {
                                  final result = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditEventScreen(event: event),
                                    ),
                                  );

                                  if (result == true && mounted) {
                                    _fetchOrganizerEvents(); // 👈 recarga eventos
                                  }
                                },
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                          onTap: () {
                            // navegar a detalle / editar
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
