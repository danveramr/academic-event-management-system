import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/modules/student/student.dart';
import 'package:event_zone/screens/organizer/assistant_list_screen.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ViewEventScreen extends StatefulWidget {
  final Map<String, dynamic> event;

  const ViewEventScreen({super.key, required this.event});

  @override
  State<ViewEventScreen> createState() => _ViewEventScreenState();
}

class _ViewEventScreenState extends State<ViewEventScreen> {
  String? nombreController;
  String? descripcionController;
  String? lugarController;

  DateTime? fecha;
  TimeOfDay? hora;
  int? categoria;

  @override
  void initState() {
    super.initState();

    final e = widget.event;

    nombreController = e['nombre'];
    descripcionController = e['descripcion'];
    lugarController = e['lugar'];

    categoria = e['categoria'];
    fecha = DateTime.tryParse(e['fecha']);

    if (e['hora'] != null) {
      final parts = e['hora'].split(':');
      hora = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  final Map<int, String> eventInterestsReverseMap = eventInterestsMap.map(
    (k, v) => MapEntry(v, k),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evento'),
        backgroundColor: AppColors.primary,
      ),
      backgroundColor: AppColors.primary,

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Nombre: $nombreController'),
            const SizedBox(height: 12),

            Text('Descripción: $descripcionController'),
            const SizedBox(height: 12),

            Text('Lugar: $lugarController'),
            const SizedBox(height: 12),

            Text(
              'Categoría: ${eventInterestsReverseMap[categoria] ?? 'Desconocida'}',
            ),
            const SizedBox(height: 12),

            Text(
              fecha != null
                  ? 'Fecha: ${fecha!.toIso8601String().split("T")[0]}'
                  : 'Sin fecha',
            ),
            const SizedBox(height: 8),

            Text(hora != null ? 'Hora: ${hora!.format(context)}' : 'Sin hora'),

            const SizedBox(height: 24),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(AppColors.filter),
                foregroundColor: WidgetStateProperty.all(AppColors.primary),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AssistantList(event: widget.event),
                  ),
                );
              },
              child: const Text('Ver lista de asistencia'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.red),
                foregroundColor: WidgetStateProperty.all(AppColors.primary),
              ),
              onPressed: () async {
                // Mostrar alerta de confirmación
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Cancelar evento'),
                    content: const Text(
                      '¿Estás seguro que quieres cancelar este evento?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Confirmar'),
                      ),
                    ],
                  ),
                );

                if (confirm != true) return;

                // Obtener token
                final token = await SessionService.token;
                if (token == null) return;

                final url = Uri.parse(
                  'http://10.0.2.2:5000/cancelEvent/${widget.event['id_evento']}',
                );

                try {
                  final response = await http.put(
                    url,
                    headers: {
                      'Authorization': 'Bearer $token',
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode({'estado': 'cancelado'}),
                  );

                  if (response.statusCode == 200) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Evento cancelado correctamente'),
                      ),
                    );

                    // Notificar a la pantalla anterior para recargar la lista
                    Navigator.pop(context, true);
                  } else {
                    throw Exception('Error cancelando evento');
                  }
                } catch (e) {
                  debugPrint('Error cancelEvent: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Error al cancelar el evento'),
                    ),
                  );
                }
              },
              child: const Text('Cancelar evento'),
            ),
          ],
        ),
      ),
    );
  }
}
