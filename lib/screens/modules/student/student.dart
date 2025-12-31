import 'dart:convert';
import 'package:event_zone/services/session_service.dart';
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
  List<dynamic> filteredEvents = [];
  bool loading = true;
  bool error = false;
  String? token;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    token = await SessionService.token;
    await fetchEvents();
  }

  Future<void> fetchEvents() async {
    try {
      final url = Uri.parse('http://10.0.2.2:5000/showEvents');

      final response = await http.get(
        url,
        headers: token != null ? {'Authorization': 'Bearer $token'} : null,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          events = jsonData["events"];
          filteredEvents = List.from(events);
          loading = false;
        });
      } else {
        setState(() {
          error = true;
          loading = false;
        });
      }
    } catch (_) {
      setState(() {
        error = true;
        loading = false;
      });
    }
  }

  void _filterEvents(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        filteredEvents = List.from(events);
      } else {
        filteredEvents = events.where((e) {
          final name = (e?["nombre"] ?? '').toString().toLowerCase();
          return name.contains(q);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const appBarColor = Color.fromARGB(255, 173, 203, 228);

    return Scaffold(
      drawer: StudentDrawer(),
      body: Stack(
        children: [
          // ========= FONDO FIJO =========
          Positioned.fill(
            child: Image.asset(
              'assets/images/fondoESCOM.jpeg',
              fit: BoxFit.cover,
            ),
          ),

          // ========= SCROLL =========
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: appBarColor,
                elevation: 4,
                surfaceTintColor: appBarColor,
                title: const Text('¡Próximos Eventos!'),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.qr_code),
                    onPressed: () {
                      Navigator.pushNamed(context, '/QR_scanner');
                    },
                  ),
                  IconButton(
                    icon: notificationIconWithBadge(),
                    onPressed: () {
                      Navigator.pushNamed(context, '/studentNotifications');
                    },
                  ),
                ],
              ),

              // SEARCH BAR FIJA
              SliverPersistentHeader(
                pinned: true,
                delegate: _SearchBarDelegate(),
              ),

              // CONTENIDO
              if (loading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              else if (error)
                const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'Error cargando eventos',
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final e = filteredEvents[index];
                    return EventCard(
                      idEvent: e["id_evento"],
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
                    );
                  }, childCount: filteredEvents.length),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ================= SEARCH BAR DELEGATE =================

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  static const double _height = 70;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final appBarTheme = Theme.of(context).appBarTheme;

    return SizedBox(
      height: _height,
      child: Material(
        color: appBarTheme.backgroundColor,
        elevation: overlapsContent ? 4 : 0,
        surfaceTintColor: appBarTheme.surfaceTintColor,
        child: SearchBar2(
          onChanged: (q) {
            final state = context
                .findAncestorStateOfType<_StudentModuleState>();
            state?._filterEvents(q);
          },
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_) => false;
}

// ================= NOTIFICATION ICON =================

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
