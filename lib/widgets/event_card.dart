import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/services/notification_service.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:math';

class EventCard extends StatefulWidget {
  final int idEvent;
  final String nameEvent;
  final String description;
  final DateTime date;
  final TimeOfDay hour;
  final String place;
  final String organizer;
  final String image;
  final VoidCallback onNotificationChanged;

  const EventCard({
    super.key,
    required this.nameEvent,
    required this.description,
    required this.date,
    required this.hour,
    required this.place,
    required this.organizer,
    required this.image,
    required this.idEvent,
    required this.onNotificationChanged,
  });

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool viewMore = false;
  String? token;

  Future<void> _generateNotification() async {
    token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/generateNotification');

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'id': widget.idEvent, 'name': widget.nameEvent}),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {});
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error al generar notificacion');
      }
    } catch (e) {
      debugPrint('Error en generateNotification: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    /*String nameEvent = 'Nombre creativo';
    String description =
        'Descripcion un poco larga para ver como queda en la interfaz del usuario ya se que podia poner UI pero el chiste es hacer este texto largo';
    DateTime date = DateTime(2025, 11, 26);
    TimeOfDay hour = TimeOfDay(hour: 16, minute: 19);
    String place = 'Auditorio';
    String organizer = 'Mosso';*/

    // FORMATEO DE FECHA
    final formattedDate = DateFormat('dd/MM/yyyy').format(widget.date);

    // FORMATEO DE HORA (24h)
    final formattedHour =
        "${widget.hour.hour.toString().padLeft(2, '0')}:${widget.hour.minute.toString().padLeft(2, '0')}";

    // AM / PM
    final period = widget.hour.period == DayPeriod.pm ? "p.m." : "a.m.";

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Container(
        decoration: BoxDecoration(
          color: getRandomPresetColor(),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: Colors.black, // color del contorno
            width: 2, // grosor del contorno
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12), // opcional
                ),
                alignment: Alignment.center,

                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        widget.nameEvent,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Image.asset('assets/images/Logo.png'),
                          SizedBox(height: 20),
                          Divider(color: Colors.black),
                          SizedBox(
                            height: 40,
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  if (viewMore == false) {
                                    viewMore = true;
                                  } else {
                                    viewMore = false;
                                  }
                                });
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.black,
                                  ),
                                  Text(
                                    viewMore == false
                                        ? 'Mostrar más'
                                        : 'Mostrar menos',
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Divider(color: Colors.black),
                        ],
                      ),
                    ),

                    Visibility(
                      visible: viewMore,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                right: 16.0,
                                bottom: 16.0,
                              ),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Descripción del evento: ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextSpan(text: widget.description),
                                  ],
                                ),
                                textAlign: TextAlign.justify,
                              ),
                            ),

                            Row(
                              children: [
                                Icon(Icons.calendar_month),
                                SizedBox(width: 5),
                                Text('Fecha: $formattedDate'),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(Icons.timer),
                                SizedBox(width: 5),

                                Text('Hora: $formattedHour $period'),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(Icons.place),
                                SizedBox(width: 5),
                                Text('Lugar: ${widget.place}'),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(Icons.person_2),
                                SizedBox(width: 5),

                                Text('Organizador: ${widget.organizer}'),
                              ],
                            ),

                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: ElevatedButton(
                                onPressed: () async {
                                  bool response = await confirmRegister(
                                    context,
                                    widget.nameEvent,
                                  );

                                  if (response) {
                                    _generateNotification();
                                    widget.onNotificationChanged();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.white, // color de fondo
                                  foregroundColor:
                                      Colors.black, // color del texto
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                    side: const BorderSide(
                                      color: Colors.black, // color del contorno
                                      width: 2, // grosor del contorno
                                    ),
                                  ),
                                  elevation: 0, // opcional: quita sombra
                                ),
                                child: const Text('Registrarse'),
                              ),
                            ),
                          ],
                        ),
                      ),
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

Color getRandomPresetColor() {
  final random = Random();
  final base = 150; // mínimo para tonos suaves

  return Color.fromARGB(
    255,
    base + random.nextInt(105), // 150–255
    base + random.nextInt(105),
    base + random.nextInt(105),
  );
}

Future<bool> confirmRegister(BuildContext context, String nameEvent) async {
  // Cerrar el drawer primero para que el diálogo se muestre limpio en el centro
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false, // modal: no se cierra tocando fuera
    builder: (context) {
      return AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.check_circle_outline, color: Colors.green),
            SizedBox(width: 8),
            Text('Confirmación de registro', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: Text.rich(
          TextSpan(
            text: 'Estás a punto de registrarte al evento ',
            children: [
              TextSpan(
                text: '"$nameEvent"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: '. Se te añadirá a la lista de asistencia.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      );
    },
  );

  if (confirmed == true) {
    // Aquí pones tu lógica de logout: limpiar tokens, cerrar sesión en backend, etc.
    // Ejemplo: Navigator.pushReplacementNamed(context, '/login');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Registro exitoso.')));
    return true;
  } else {
    // Canceló
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Cancelado')));
    return false;
  }
}
