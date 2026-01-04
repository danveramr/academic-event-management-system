import 'dart:convert';
import 'dart:io';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/screens/modules/student/student.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CreateEvents extends StatefulWidget {
  const CreateEvents({super.key});

  @override
  State<CreateEvents> createState() => _CreateEventsState();
}

class _CreateEventsState extends State<CreateEvents> {
  String? token;

  // Controladores del formulario
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _lugarController = TextEditingController();
  int? _categoria;
  String? _place;
  DateTime? _fecha;
  TimeOfDay? _hora;
  final picker = ImagePicker();
  XFile? imagen;

  ImageProvider? profileImageProvider;
  bool isLoadingImage = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _lugarController.dispose();
    super.dispose();
  }

  Future<void> _pickFecha() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _fecha = picked);
  }

  Future<void> _pickHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hora ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _hora = picked);
  }

  Map<String, dynamic> buildPayload() {
    return {
      'nombre': _nombreController.text,
      'descripcion': _descripcionController.text,
      'categoria': _categoria,
      'fecha': _fecha?.toIso8601String().split('T')[0],
      'hora': _hora != null
          ? '${_hora!.hour.toString().padLeft(2, '0')}:${_hora!.minute.toString().padLeft(2, '0')}:00'
          : null,
      'lugar': _place ?? _lugarController.text,
    };
  }

  Future<void> _createEvent() async {
    token = await SessionService.token;

    if (token == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No se encontró token')));
      return;
    }

    if (!_formKey.currentState!.validate() ||
        _categoria == null ||
        _fecha == null ||
        _hora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    final uri = Uri.parse('http://10.0.2.2:5000/createEvent');

    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';

    // Campos de texto
    request.fields['nombre'] = _nombreController.text;
    request.fields['descripcion'] = _descripcionController.text;
    request.fields['categoria'] = _categoria.toString();
    request.fields['fecha'] = _fecha!.toIso8601String().split('T')[0];
    request.fields['hora'] =
        '${_hora!.hour.toString().padLeft(2, '0')}:${_hora!.minute.toString().padLeft(2, '0')}';
    request.fields['lugar'] = _place!;

    // Imagen (opcional)
    if (imagen != null) {
      request.files.add(
        await http.MultipartFile.fromPath('imagen', imagen!.path),
      );
    }

    try {
      final response = await request.send();

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Evento creado correctamente')),
        );
        Navigator.pop(context);
      } else if (response.statusCode == 401) {
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${response.statusCode}')),
        );
      }
    } catch (e) {
      debugPrint('Error creando evento: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error al crear evento')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Creación de eventos'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Nombre
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del evento',
                ),
                maxLength: 100,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Obligatorio' : null,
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
                          : const Center(child: Icon(Icons.image, size: 60)),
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

              // Descripción
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              // Categoría
              DropdownButtonFormField<int>(
                value: _categoria,
                decoration: const InputDecoration(labelText: 'Categoría'),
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
                                orElse: () => const MapEntry('Desconocido', 0),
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
                      _fecha != null
                          ? 'Fecha: ${_fecha!.toLocal().toIso8601String().split('T')[0]}'
                          : 'Selecciona fecha',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickFecha,
                    child: const Text('Elegir'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Hora
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _hora != null
                          ? 'Hora: ${_hora!.format(context)}'
                          : 'Selecciona hora',
                    ),
                  ),
                  TextButton(onPressed: _pickHora, child: const Text('Elegir')),
                ],
              ),
              const SizedBox(height: 12),

              // Lugar
              DropdownButtonFormField<String>(
                value: _place,
                decoration: const InputDecoration(labelText: 'Lugar'),
                items: places
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) => setState(() => _place = val),
                validator: (v) => v == null ? 'Seleccione lugar' : null,
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _createEvent,
                child: const Text('Crear Evento'),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: AppColors.primary,
      drawer: Builder(
        builder: (context) {
          return StudentDrawer();
        },
      ),
    );
  }
}
