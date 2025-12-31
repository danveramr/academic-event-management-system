import 'dart:convert';
import 'dart:math';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:event_zone/widgets/drawer.dart';
// import 'package:event_zone/widgets/interest.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class StudentProfile extends StatefulWidget {
  const StudentProfile({super.key});

  @override
  State<StudentProfile> createState() => _StudentProfileState();
}

class _StudentProfileState extends State<StudentProfile> {
  String? token;
  String name = '';
  String flastName = '';
  String mlastName = '';
  String boleta = '';
  String fullName = '';
  ImageProvider? profileImageProvider;
  bool isLoadingImage = true;

  final nameController = TextEditingController();
  final flastnameController = TextEditingController();
  final mlastnameController = TextEditingController();
  final boletaController = TextEditingController();

  // Opciones disponibles en el popup
  final List<String> eventInterests = [
    '📚 Académicos',
    '🎭 Culturales / Artísticos',
    '🏅 Reconocimientos y Ceremonias',
    '🏫 Eventos Escolares Generales',
    '🎉 Sociales / Recreativos',
    '🏆 Deportivos',
  ];
  //Mapa para obtener id
  final Map<String, int> eventInterestsMap = {
    '📚 Académicos': 1,
    '🎭 Culturales / Artísticos': 2,
    '🏅 Reconocimientos y Ceremonias': 3,
    '🏫 Eventos Escolares Generales': 4,
    '🎉 Sociales / Recreativos': 5,
    '🏆 Deportivos': 6,
  };

  // Intereses que ya muestra el perfil (lista editable)
  List<String> userInterests = [];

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
                                  onPressed: () async {
                                    bool success = true;

                                    if (selectedInterests.isNotEmpty) {
                                      success = await _addUserInterests(
                                        selectedInterests.toList(),
                                      );
                                    }

                                    if (success) {
                                      // Refresh local interests and close overlay
                                      await _getUserInterests();
                                      setStateOverlay(() {
                                        selectedInterests.clear();
                                      });
                                      _removeOverlay();

                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Intereses añadidos'),
                                          ),
                                        );
                                      }
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Error añadiendo intereses',
                                            ),
                                          ),
                                        );
                                      }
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

    overlay.insert(_overlayEntry!);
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
                              controller: nameController,
                              decoration: InputDecoration(hintText: name),
                            ),
                            TextField(
                              controller: flastnameController,
                              decoration: InputDecoration(hintText: flastName),
                            ),

                            TextField(
                              controller: mlastnameController,
                              decoration: InputDecoration(hintText: mlastName),
                            ),

                            TextField(
                              controller: boletaController,
                              decoration: InputDecoration(hintText: boleta),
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
                                    _updateInfo();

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
                                          content: Text('Datos actualizados'),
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

    overlay.insert(_overlayEntry2!);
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
    _fetchProfileImage();
    _getUserInterests();
  }

  Map<String, dynamic> buildPayload() {
    final Map<String, dynamic> data = {};

    if (nameController.text.isNotEmpty && nameController.text != name) {
      data['nombre'] = nameController.text;
    }

    if (flastnameController.text.isNotEmpty &&
        flastnameController.text != flastName) {
      data['apellidoP'] = flastnameController.text;
    }

    if (mlastnameController.text.isNotEmpty &&
        mlastnameController.text != mlastName) {
      data['apellidoM'] = mlastnameController.text;
    }

    if (boletaController.text.isNotEmpty && boletaController.text != boleta) {
      data['boleta'] = boletaController.text;
    }

    return data;
  }

  Future<void> _updateInfo() async {
    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/updateProfile');

      final payload = buildPayload();

      if (payload.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No hay cambios para guardar')));
        return;
      }

      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        setState(() {
          // Ejemplo: ajusta a tus campos reales
          name = jsonData['nombre'];
          flastName = jsonData['apellidoP'];
          mlastName = jsonData['apellidoM'];
          boleta = jsonData['boleta'];

          fullName = '$name $flastName $mlastName';
        });
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error actualizando perfil');
      }
    } catch (e) {
      debugPrint('Error en updateInfo: $e');
    }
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
          boleta = jsonData['boleta'];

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

  Future<void> _getUserInterests() async {
    final token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/userInterests');

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);

        setState(() {
          userInterests = jsonData.map((e) => e['nombre'] as String).toList();
        });
      } else if (response.statusCode == 401) {
        // Token inválido o expirado
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error obteniendo intereses');
      }
    } catch (e) {
      debugPrint('Error en getUserInterest: $e');
    }
  }

  Future<void> _registerImage() async {
    final picker = ImagePicker();
    final XFile? imagen = await picker.pickImage(source: ImageSource.gallery);

    if (imagen == null) return;

    try {
      final token = await SessionService.token;
      if (token == null) throw Exception('Token no encontrado');

      final uri = Uri.parse('http://10.0.2.2:5000/registerImage');

      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..files.add(await http.MultipartFile.fromPath('imagen', imagen.path));

      final response = await request.send();

      if (response.statusCode == 201) {
        debugPrint('Imagen subida correctamente');
        setState(() {});
      } else if (response.statusCode == 401) {
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error al subir imagen');
      }
    } catch (e) {
      debugPrint('Error registerImage: $e');
    }
  }

  Future<void> _fetchProfileImage() async {
    final token = await SessionService.token;

    if (token == null) return null;

    final url = Uri.parse('http://10.0.2.2:5000/getProfileImage');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final base64Image = data['imagen_base64'];
      setState(() {
        isLoadingImage = false;
        profileImageProvider = MemoryImage(base64Decode(base64Image));
      });
    } else {
      // Si no hay imagen o error, asigna null para que muestre icono por defecto
      setState(() {
        profileImageProvider = null;
        isLoadingImage = false;
      });
    }
  }

  void onDeleteInterest(String interestName) {
    final interesId = eventInterestsMap[interestName];

    if (interesId != null) {
      _deleteInterest(interesId);
    } else {
      debugPrint('Interés no encontrado en el mapa');
    }
  }

  Future<void> _deleteInterest(int interesId) async {
    final token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      final url = Uri.parse('http://10.0.2.2:5000/userInterests/$interesId');

      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        // Volver a cargar intereses o remover localmente
        await _getUserInterests();
      } else if (response.statusCode == 401) {
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error eliminando interés');
      }
    } catch (e) {
      debugPrint('Error en deleteInterest: $e');
    }
  }

  Future<bool> _addUserInterests(List<String> interests) async {
    final token = await SessionService.token;

    try {
      if (token == null) {
        throw Exception('Token no encontrado');
      }

      // Convertir nombres a IDs
      final List<int> interestIds = interests
          .map((name) => eventInterestsMap[name])
          .whereType<int>() // elimina nulls
          .toList();

      if (interestIds.isEmpty) return false;

      final url = Uri.parse('http://10.0.2.2:5000/userInterests');

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'interests': interestIds}),
      );

      if (response.statusCode == 200) {
        debugPrint('Intereses insertados correctamente');
        // Indicate success
        return true;
      } else if (response.statusCode == 401) {
        await SessionService.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        throw Exception('Error insertando intereses');
      }
    } catch (e) {
      debugPrint('Error en addUserInterests: $e');
      return false;
    }
    return false;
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
        backgroundColor: AppColors.primary,
      ),
      drawer: const StudentDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: profileImageProvider,
                    child: isLoadingImage
                        ? const CircularProgressIndicator()
                        : profileImageProvider == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.blue,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(
                          Icons.add,
                          size: 18,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          _registerImage();
                        },
                      ),
                    ),
                  ),
                ],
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
                boleta,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const Divider(
                indent: 20,
                endIndent: 20,
                height: 28,
                thickness: 2,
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
                          onTap: () {
                            onDeleteInterest(interest);
                            setState(() {});
                          },
                          //setState(() => userInterests.remove(interest)),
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
      backgroundColor: AppColors.primary,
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
