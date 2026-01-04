import 'dart:convert';
import 'dart:typed_data';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Event extends StatefulWidget {
  final int? idEvent;
  final String title;
  final DateTime? date;
  final TimeOfDay? hour;
  final String place;
  final String? imageUrl;

  const Event({
    super.key,
    this.idEvent,
    required this.title,
    this.date,
    this.hour,
    required this.place,
    this.imageUrl,
  });

  @override
  State<Event> createState() => _EventState();
}

class _EventState extends State<Event> {
  Uint8List? _imageBytes;
  bool _loading = false;
  // shared cache to avoid repeated requests
  static final Map<int, Uint8List?> _imageCache = {};
  static final Map<int, int> _imageStatus = {};
  static final Map<int, Future<void>> _loadingFutures = {};

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatHour(TimeOfDay? hour) {
    if (hour == null) return '';
    final h = hour.hour.toString().padLeft(2, '0');
    final m = hour.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void initState() {
    super.initState();
    if ((widget.imageUrl == null || widget.imageUrl!.isEmpty) &&
        widget.idEvent != null) {}
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.filter,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGEN
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 150,
                  height: 250,
                  child: Image.network(
                    'http://10.0.2.2:5000/eventImage/${widget.idEvent}',
                    fit: BoxFit
                        .cover, // opcional, ajusta cómo se muestra la imagen
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.image_not_supported, size: 50);
                    },
                  ),
                ),
              ),
            ),

            // CONTENIDO
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.place),
                    const SizedBox(height: 6),

                    if (widget.date != null)
                      Text('Fecha: ${_formatDate(widget.date)}'),

                    if (widget.hour != null)
                      Text('Hora: ${_formatHour(widget.hour)}'),

                    const SizedBox(height: 16),

                    // BOTONES
                    Wrap(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/login');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.button,
                          ),
                          child: const Text(
                            'Mostrar código QR',
                            style: TextStyle(color: Colors.black),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Center(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/login');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.button,
                            ),
                            child: const Text(
                              'Cancelar registro',
                              style: TextStyle(color: Colors.black),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
