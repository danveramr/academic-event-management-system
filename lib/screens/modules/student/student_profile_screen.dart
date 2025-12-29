import 'dart:convert';
import 'dart:math';

import 'package:event_zone/services/session_service.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/interest.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class StudentProfile extends StatefulWidget {
  const StudentProfile({super.key});

  @override
  State<StudentProfile> createState() => _StudentProfileState();
}

class _StudentProfileState extends State<StudentProfile> {
  final String studentImagePath = 'assets/images/sheldonCooper.jpeg';
  String? token;
  late String name;
  late String flastName;
  late String mlastName;
  String fullName = '';
  String studentId = '2025630000';

  // Opciones disponibles en el popup
  final List<String> eventInterests = [
    '📚 Académicos',
    '🎭 Culturales / Artísticos',
    '🏅 Reconocimientos y Ceremonias',
    '🏫 Eventos Escolares Generales',
    '🎉 Sociales / Recreativos',
    '🏆 Deportivos',
  ];

  // Intereses que ya muestra el perfil (lista editable)
  List<String> userInterests = [
    'Sis',
    'Non',
    'EjemploDemasiadoLargoParaVerQuePasa',
    'OtroEjemplo',
    'AsiQuedaGod',
  ];

  // Selecciones temporales dentro del popup
  final Set<String> selectedInterests = {};

  OverlayEntry? _overlayEntry;
  OverlayEntry? _overlayEntry2;

  void _showOverlayPopup(BuildContext context, List<String> items) {
    // Cerrar drawer si está abierto para evitar problemas de overlay
    //Navigator.of(context).maybePop();

    final overlay = Overlay.of(context);
    final size = MediaQuery.of(context).size;

    // Si ya hay un overlay mostrado, no insertamos otro
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            // Tocar fuera del popup cierra el overlay
            _removeOverlay();
          },
          child: Material(
            color: Colors.black38, // fondo semitransparente
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: size.width * 0.9,
                  maxHeight: size.height * 0.7,
                  minWidth: 280,
                ),
                child: Material(
                  borderRadius: BorderRadius.circular(12),
                  elevation: 24,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    // StatefulBuilder permite actualizar SOLO el contenido del overlay
                    child: StatefulBuilder(
                      builder: (context, setStateOverlay) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Selecciona intereses',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Flexible(
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final item = items[i];
                                  final isSelected = selectedInterests.contains(
                                    item,
                                  );

                                  return InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      // Actualiza la selección local del popup (usa setStateOverlay)
                                      setStateOverlay(() {
                                        if (isSelected) {
                                          selectedInterests.remove(item);
                                        } else {
                                          selectedInterests.add(item);
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: isSelected
                                            ? Colors.blue.withOpacity(0.12)
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.blue
                                              : Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(child: Text(item)),
                                          if (isSelected)
                                            const Icon(
                                              Icons.check,
                                              color: Colors.blue,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    // cancelar: limpiar selección temporal y cerrar
                                    setStateOverlay(() {
                                      selectedInterests.clear();
                                    });
                                    _removeOverlay();
                                  },
                                  child: const Text('Cancelar'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    // Confirmar: añadir selecciones a la lista visible del usuario
                                    if (selectedInterests.isNotEmpty) {
                                      setState(() {
                                        // Añadir solo los que no existan ya
                                        for (final s in selectedInterests) {
                                          if (!userInterests.contains(s)) {
                                            userInterests.add(s);
                                          }
                                        }
                                      });
                                    }
                                    // Limpiar selección y cerrar
                                    setStateOverlay(() {
                                      selectedInterests.clear();
                                    });
                                    _removeOverlay();
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Intereses añadidos'),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Confirmar'),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay?.insert(_overlayEntry!);
  }

  void _showOverlayPopup2(BuildContext context) {
    // Cerrar drawer si está abierto para evitar problemas de overlay
    //Navigator.of(context).maybePop();

    final overlay = Overlay.of(context);
    final size = MediaQuery.of(context).size;

    // Si ya hay un overlay mostrado, no insertamos otro
    if (_overlayEntry2 != null) return;

    _overlayEntry2 = OverlayEntry(
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            // Tocar fuera del popup cierra el overlay
            _removeOverlay2();
          },
          child: Material(
            color: Colors.black38, // fondo semitransparente
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: size.width * 0.9,
                  maxHeight: size.height * 0.7,
                  minWidth: 280,
                ),
                child: Material(
                  borderRadius: BorderRadius.circular(12),
                  elevation: 24,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    // StatefulBuilder permite actualizar SOLO el contenido del overlay
                    child: StatefulBuilder(
                      builder: (context, setStateOverlay) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Editar perfil',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const SizedBox(height: 12),
                            TextField(
                              decoration: InputDecoration(hintText: fullName),
                            ),
                            TextField(
                              decoration: InputDecoration(hintText: studentId),
                            ),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    // cancelar: limpiar selección temporal y cerrar
                                    setStateOverlay(() {
                                      selectedInterests.clear();
                                    });
                                    _removeOverlay2();
                                  },
                                  child: const Text('Cancelar'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    // Confirmar: añadir selecciones a la lista visible del usuario
                                    if (selectedInterests.isNotEmpty) {
                                      setState(() {
                                        // Añadir solo los que no existan ya
                                        for (final s in selectedInterests) {
                                          if (!userInterests.contains(s)) {
                                            userInterests.add(s);
                                          }
                                        }
                                      });
                                    }
                                    // Limpiar selección y cerrar
                                    setStateOverlay(() {
                                      selectedInterests.clear();
                                    });
                                    _removeOverlay2();
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Intereses añadidos'),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Confirmar'),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay?.insert(_overlayEntry2!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _removeOverlay2() {
    _overlayEntry2?.remove();
    _overlayEntry2 = null;
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    token = await SessionService.token;
    await infoProfile();
  }

  Future<void> infoProfile() async {
    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/infoProfile');

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {
          // Ejemplo: ajusta a tus campos reales
          name = jsonData['nombre'];
          flastName = jsonData['apellidoP'];
          mlastName = jsonData['apellidoM'];

          fullName = '$name $flastName $mlastName';
        });
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error obteniendo perfil');
      }
    } catch (e) {
      debugPrint('Error en infoProfile: $e');
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              _showOverlayPopup2(context);
            },
            icon: Icon(Icons.edit),
          ),
        ],
      ),
      drawer: const StudentDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              CircleAvatar(
                radius: 60,
                backgroundImage: AssetImage(studentImagePath),
              ),
              const SizedBox(height: 10),
              Text(
                fullName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                studentId,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const Divider(
                indent: 20,
                endIndent: 20,
                height: 28,
                thickness: 1,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Tus intereses', style: TextStyle(fontSize: 16)),
              ),

              // Mostrar intereses añadidos por el usuario
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: userInterests.map((interest) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.08,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    constraints: BoxConstraints(
                      // Limita el ancho máximo del "chip" (ajusta el 0.45 a lo que quieras)
                      maxWidth: MediaQuery.of(context).size.width * 0.4,
                    ),
                    decoration: BoxDecoration(
                      color: getRandomPresetColor(),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          // importante: permite que Text use el espacio limitado y haga wrap
                          child: Text(
                            interest,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () =>
                              setState(() => userInterests.remove(interest)),
                          child: const Icon(Icons.close, size: 16),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => _showOverlayPopup(context, eventInterests),
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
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
