import 'dart:convert';
import 'dart:typed_data';

// imports trimmed: only keep what's used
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
  final VoidCallback onNotificationChanged;
  final void Function(int idEvent)? onEventRegistered;

  const EventCard({
    super.key,
    required this.idEvent,
    required this.nameEvent,
    required this.description,
    required this.date,
    required this.hour,
    required this.place,
    required this.organizer,
    required this.onNotificationChanged,
    this.onEventRegistered,
  });

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool viewMore = false;
  String? token;
  Uint8List? _imageBytes;
  bool _loadingImage = false;
  // In-memory cache shared by all EventCard instances to avoid repeated requests
  // Key: event id -> value: bytes (null means no image or forbidden)
  static final Map<int, Uint8List?> _imageCache = {};
  // Key: event id -> status code: 200, 403, 404, etc.
  static final Map<int, int> _imageStatus = {};
  // Key: event id -> pending future for ongoing request
  static final Map<int, Future<void>> _loadingFutures = {};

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
              onPressed: () {
                if (widget.onEventRegistered != null) {
                  widget.onEventRegistered!(widget.idEvent);
                }

                Navigator.of(context).pop(true);
              },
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

  @override
  void initState() {
    super.initState();
    //_loadEventImage();
  }

  Future<void> _loadEventImage() async {
    final id = widget.idEvent;

    // If we already have a cached status, use it (even if null image)
    if (_imageCache.containsKey(id)) {
      if (mounted) setState(() => _imageBytes = _imageCache[id]);
      return;
    }

    // If a request for this id is already in progress, await it instead of spawning another
    if (_loadingFutures.containsKey(id)) {
      try {
        await _loadingFutures[id];
        if (mounted) setState(() => _imageBytes = _imageCache[id]);
      } catch (_) {
        // ignore errors here; fallback will be used
      }
      return;
    }

    // Start a new load and store the future so other instances can await it
    final future = () async {
      try {
        if (mounted) setState(() => _loadingImage = true);
        final t = await SessionService.token;
        if (t == null) return;

        final url = Uri.parse('http://10.0.2.2:5000/eventImage/$id');
        final response = await http.get(
          url,
          headers: {'Authorization': 'Bearer $t'},
        );

        _imageStatus[id] = response.statusCode;

        if (response.statusCode == 200) {
          // If the server returns JSON (legacy), try to use imagen_base64
          final contentType = response.headers['content-type'] ?? '';
          if (contentType.contains('application/json')) {
            try {
              final jsonData = json.decode(response.body);
              String? base64Str = jsonData['imagen_base64'] as String?;
              debugPrint(
                'eventImage($id) response contains base64: ${base64Str != null}',
              );
              if (base64Str != null && base64Str.isNotEmpty) {
                final commaIndex = base64Str.indexOf(',');
                if (commaIndex != -1)
                  base64Str = base64Str.substring(commaIndex + 1);
                final bytes = base64Decode(base64Str);
                debugPrint(
                  'eventImage($id) decoded image bytes: ${bytes.length}',
                );
                _imageCache[id] = bytes;
                if (mounted) setState(() => _imageBytes = bytes);
              } else {
                _imageCache[id] = null;
              }
            } catch (e) {
              debugPrint('eventImage($id) JSON parse/base64 decode error: $e');
              _imageCache[id] = null;
            }
          } else {
            // Assume binary body (raw image bytes)
            final bytes = response.bodyBytes;
            debugPrint('eventImage($id) binary image bytes: ${bytes.length}');
            if (bytes.isNotEmpty) {
              _imageCache[id] = bytes;
              if (mounted) setState(() => _imageBytes = bytes);
            } else {
              _imageCache[id] = null;
            }
          }
        } else if (response.statusCode == 401) {
          await SessionService.clear();
          if (mounted) Navigator.pushReplacementNamed(context, '/login');
        } else if (response.statusCode == 403 || response.statusCode == 404) {
          // cache no-image or forbidden so we avoid re-requesting while scrolling
          _imageCache[id] = null;
        } else {
          // other errors: do not cache so transient errors can be retried later
        }
      } catch (e) {
        debugPrint('Error cargando imagen del evento: $e');
      } finally {
        if (mounted) setState(() => _loadingImage = false);
      }
    }();

    _loadingFutures[id] = future;

    try {
      await future;
    } finally {
      _loadingFutures.remove(id);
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
          color: getPresetColorFromId(widget.idEvent),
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
                          Image.network(
                            'http://10.0.2.2:5000/eventImage/${widget.idEvent}',
                            fit: BoxFit
                                .cover, // opcional, ajusta cómo se muestra la imagen
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.image_not_supported,
                                size: 50,
                              );
                            },
                          ),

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

Color getPresetColorFromId(int id) {
  final random = Random(id); // 👈 semilla fija
  const base = 150;

  return Color.fromARGB(
    255,
    base + random.nextInt(105),
    base + random.nextInt(105),
    base + random.nextInt(105),
  );
}
