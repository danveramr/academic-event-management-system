import 'dart:convert';

import 'package:event_zone/core/colors.dart';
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
  late TextEditingController nombreController;
  late TextEditingController descripcionController;
  late TextEditingController lugarController;

  DateTime? fecha;
  TimeOfDay? hora;
  int? categoria;

  @override
  void initState() {
    super.initState();

    final e = widget.event;

    nombreController = TextEditingController(text: e['nombre']);
    descripcionController = TextEditingController(text: e['descripcion'] ?? '');
    lugarController = TextEditingController(text: e['lugar']);

    categoria = e['categoria'];
    fecha = DateTime.tryParse(e['fecha']);

    if (e['hora'] != null) {
      final parts = e['hora'].split(':');
      hora = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }
  }

  @override
  void dispose() {
    nombreController.dispose();
    descripcionController.dispose();
    lugarController.dispose();
    super.dispose();
  }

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
            TextFormField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: descripcionController,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: lugarController,
              decoration: const InputDecoration(labelText: 'Lugar'),
            ),
            const SizedBox(height: 12),

            Text('Categoría: $categoria'),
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
              onPressed: () {
                // aquí luego llamas al endpoint UPDATE
              },
              child: const Text('Cancelar evento'),
            ),
          ],
        ),
      ),
    );
  }
}
