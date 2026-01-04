import 'dart:convert';
import 'dart:io';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/modules/student/student.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class EditEventScreen extends StatefulWidget {
  final Map<String, dynamic> event;

  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  late TextEditingController nombreController;
  late TextEditingController descripcionController;
  late TextEditingController lugarController;
  final _formKey = GlobalKey<FormState>();

  DateTime? fecha;
  TimeOfDay? hora;
  int? categoria;
  bool saving = false;

  int? _categoria;
  String? _place;
  DateTime? _fecha;
  TimeOfDay? _hora;
  final picker = ImagePicker();
  XFile? imagen;
  ImageProvider? profileImageProvider;
  bool isLoadingImage = true;

  Future<void> _pickFecha() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: fecha ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => fecha = picked);
  }

  Future<void> _pickHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: hora ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => hora = picked);
  }

  String getCategoryLabel(int? categoria) {
    if (categoria == null) return 'Sin categoría';

    return eventInterestsMap.entries
        .firstWhere(
          (e) => e.value == categoria,
          orElse: () => const MapEntry('Desconocida', 0),
        )
        .key;
  }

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

  Future<void> _saveChanges() async {
    final token = await SessionService.token;
    if (token == null) return;

    setState(() => saving = true);

    final url = Uri.parse(
      'http://10.0.2.2:5000/updateEvent/${widget.event['id_evento']}',
    );

    final body = {
      'nombre': nombreController.text.trim(),
      'descripcion': descripcionController.text.trim(),
      'lugar': lugarController.text.trim(),
      'categoria': categoria,
      'fecha': fecha?.toIso8601String().split('T')[0],
      'hora': hora != null
          ? '${hora!.hour.toString().padLeft(2, '0')}:${hora!.minute.toString().padLeft(2, '0')}:00'
          : null,
    };

    try {
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Evento actualizado')));
        Navigator.pop(context, true); // 👈 vuelve y notifica éxito
      } else {
        throw Exception('Error actualizando evento');
      }
    } catch (e) {
      debugPrint('Error updateEvent: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error al guardar cambios')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edición'),
        backgroundColor: AppColors.primary,
      ),
      backgroundColor: AppColors.primary,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nombreController,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                  ),
                  const SizedBox(height: 12),
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: MediaQuery.of(context)!.size.height * 0.4,
                          color: AppColors.filter,
                          child: profileImageProvider != null
                              ? Image(
                                  image: profileImageProvider!,
                                  fit: BoxFit.cover,
                                )
                              : const Center(
                                  child: Icon(Icons.image, size: 60),
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.blue,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.add, color: Colors.white),
                            onPressed: () async {
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (picked != null) {
                                setState(() {
                                  imagen = picked;
                                  profileImageProvider = FileImage(
                                    File(picked.path),
                                  );
                                  isLoadingImage = false;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: descripcionController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<int>(
                    value: categoria,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    items: List.generate(5, (i) => i + 1)
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              // find the label (key) whose value matches the category id,
                              // or show 'Desconocido' if not found
                              eventInterestsMap.entries
                                  .firstWhere(
                                    (e) => e.value == c,
                                    orElse: () =>
                                        const MapEntry('Desconocido', 0),
                                  )
                                  .key,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _categoria = val),
                    validator: (v) => v == null ? 'Seleccione categoría' : null,
                  ),
                  const SizedBox(height: 12),

                  // Fecha
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          fecha != null
                              ? 'Fecha: ${fecha!.toLocal().toIso8601String().split('T')[0]}'
                              : 'Selecciona fecha',
                        ),
                      ),
                      TextButton(
                        onPressed: _pickFecha,
                        child: const Text('Modificar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Hora
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hora != null
                              ? 'Hora: ${hora!.format(context)}'
                              : 'Selecciona hora',
                        ),
                      ),
                      TextButton(
                        onPressed: _pickHora,
                        child: const Text('Modificar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Lugar
                  DropdownButtonFormField<String>(
                    value: _place,
                    decoration: InputDecoration(
                      labelText: lugarController.text,
                    ),
                    items: places
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (val) => setState(() => _place = val),
                    validator: (v) => v == null ? 'Seleccione lugar' : null,
                  ),

                  ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        AppColors.filter,
                      ),
                      foregroundColor: WidgetStateProperty.all(
                        AppColors.primary,
                      ),
                    ),
                    onPressed: saving ? null : _saveChanges,
                    child: saving
                        ? const CircularProgressIndicator()
                        : const Text('Guardar cambios'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
