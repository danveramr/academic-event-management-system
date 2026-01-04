import 'dart:convert';
import 'package:event_zone/services/session_service.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Event extends StatefulWidget {
  final int idEvent;
  final String title;
  final DateTime? date;
  final TimeOfDay? hour;
  final String place;
  final void Function(int idEvent) onDeleted;

  const Event({
    super.key,
    required this.idEvent,
    required this.title,
    this.date,
    this.hour,
    required this.place,
    required this.onDeleted,
  });

  @override
  State<Event> createState() => _EventState();
}

class _EventState extends State<Event> {
  String? token;

  String _formatDate(DateTime? date) =>
      date == null ? '' : '${date.day}/${date.month}/${date.year}';

  String _formatHour(TimeOfDay? hour) => hour == null
      ? ''
      : '${hour.hour}:${hour.minute.toString().padLeft(2, '0')}';

  Future<void> _showQr(BuildContext context) async {
    token = await SessionService.token;

    final response = await http.post(
      Uri.parse('http://10.0.2.2:5000/generateQr'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'evento_id': widget.idEvent}),
    );

    if (response.statusCode != 200) return;

    final qrData = response.body;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Código QR', textAlign: TextAlign.center),
        content: SizedBox(
          width: 260, // 👈 CLAVE
          child: Column(
            mainAxisSize: MainAxisSize.min, // 👈 CLAVE
            children: [
              QrImageView(
                data: qrData,
                size: 220,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 12),
              const Text(
                'Muestra este código al ingresar',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<bool?> showCancelDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Cancelar registro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black), // estilo base
            children: [
              const TextSpan(
                text: '¿Estás seguro de que deseas cancelar tu registro a ',
              ),
              TextSpan(
                text: '"${widget.title}"', // 👈 aquí va en negritas
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: '?\n\nEsta acción no se puede deshacer.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No', style: TextStyle(color: Colors.black)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.button),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sí, cancelar',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelRegistration(BuildContext context) async {
    final confirm = await showCancelDialog(context);
    if (confirm != true) return;

    final token = await SessionService.token;
    if (token == null) return;

    final url = Uri.parse(
      'http://10.0.2.2:5000/cancelRegistration/${widget.idEvent}',
    );

    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Registro cancelado')));
        widget.onDeleted(widget.idEvent!);
      } else {
        throw Exception('Error al cancelar registro');
      }
    } catch (e) {
      debugPrint('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cancelar el registro')),
      );
    }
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
          children: [
            SizedBox(
              width: 150,
              height: 250,
              child: Image.network(
                'http://10.0.2.2:5000/eventImage/${widget.idEvent}',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.image_not_supported, size: 50);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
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
                  Text(widget.place),
                  if (widget.date != null)
                    Text('Fecha: ${_formatDate(widget.date)}'),
                  if (widget.hour != null)
                    Text('Hora: ${_formatHour(widget.hour)}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _showQr(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.button,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.qr_code, color: Colors.black),
                        SizedBox(width: 5),
                        const Text(
                          'Mostrar código QR',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 5),
                  ElevatedButton(
                    onPressed: () => _cancelRegistration(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.close, color: Colors.black),
                        SizedBox(width: 10),

                        const Text(
                          'Cancelar registro ',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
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
