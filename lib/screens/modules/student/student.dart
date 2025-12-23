import 'dart:convert';
import 'package:event_zone/core/colors.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/event_card.dart';
import 'package:event_zone/widgets/searchbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class StudentModule extends StatefulWidget {
  const StudentModule({super.key});

  @override
  State<StudentModule> createState() => _StudentModuleState();
}

class _StudentModuleState extends State<StudentModule> {
  List<dynamic> events = [];
  bool loading = true;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    try {
      final url = Uri.parse('http://10.0.2.2:5000/showEvents');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          events = jsonData["events"];
          loading = false;
        });
      } else {
        setState(() {
          error = true;
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = true;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 173, 203, 228),
      //extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('¡Próximos Eventos!'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/QR_scanner');
            },
            icon: Icon(Icons.qr_code),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/studentNotifications');
            },
            icon: notificationIconWithBadge(),
          ),
        ],
        backgroundColor: Colors.transparent,
      ),
      drawer: StudentDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/fondoESCOM.jpeg'),
            fit: BoxFit.cover,
          ),
        ),
        child: loading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : error
            ? const Center(
                child: Text(
                  "Error cargando eventos",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(top: 90),
                children: [
                  SearchBar2(),
                  const SizedBox(height: 20),

                  // LISTA DE TARJETAS
                  ...events.map(
                    (e) => EventCard(
                      nameEvent: e["nombre"],
                      description: e["descripcion"],
                      date: DateTime.parse(e["fecha"]),
                      hour: TimeOfDay(
                        hour: int.parse(e["hora"].split(":")[0]),
                        minute: int.parse(e["hora"].split(":")[1]),
                      ),
                      place: e["lugar"],
                      organizer: e["id_organizador"].toString(),
                      image: e["imagen"] ?? "",
                      category: e["categoria"],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

Widget notificationIconWithBadge() {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.notifications, size: 26),
      Positioned(
        right: -2,
        top: -2,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          child: const Text(
            '3',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ],
  );
}
