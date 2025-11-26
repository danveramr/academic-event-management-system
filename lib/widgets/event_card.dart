import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';

class EventCard extends StatelessWidget {
  const EventCard({super.key});

  @override
  Widget build(BuildContext context) {
    String description =
        'Descripcion un poco larga para ver como queda en la interfaz del usuario ya se que podia poner UI pero el chiste es hacer este texto largo';
    DateTime date = DateTime(2025, 11, 26);
    TimeOfDay hour = TimeOfDay(hour: 16, minute: 19);
    String place = 'Auditorio';
    String organizer = 'Mosso';

    // FORMATEO DE FECHA
    final formattedDate = DateFormat('dd/MM/yyyy').format(date);

    // FORMATEO DE HORA (24h)
    final formattedHour =
        "${hour.hour.toString().padLeft(2, '0')}:${hour.minute.toString().padLeft(2, '0')}";

    // AM / PM
    final period = hour.period == DayPeriod.pm ? "p.m." : "a.m.";

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Container(
        width: 400,
        color: getRandomPresetColor(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Image.asset('assets/images/Logo.png'),
            ),
            Text('Descripción del evento: $description\n'),
            Text('Fecha: $formattedDate'),
            Text('Hora: $formattedHour $period'),
            Text('Lugar: $place'),
            Text('Organizador: $organizer'),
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
