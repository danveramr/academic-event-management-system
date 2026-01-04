import 'dart:convert';
import 'package:event_zone/l10n/app_localizations.dart';
import 'package:event_zone/services/notification_service.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:event_zone/widgets/event_card.dart';
import 'package:event_zone/widgets/searchbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';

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

final List<String> places = ['📍Auditorio', '📍Sala 14', '📍Explanada'];

class StudentModule extends StatefulWidget {
  const StudentModule({super.key});

  @override
  State<StudentModule> createState() => _StudentModuleState();
}

class _StudentModuleState extends State<StudentModule> {
  List<dynamic> events = [];
  List<dynamic> filteredEvents = [];

  List<String> selectedCategories = [];
  List<String> selectedPlaces = [];
  DateTime? selectedDate;

  String currentQuery = '';
  bool loading = true;
  bool error = false;
  bool noEvents = false;

  String? token;
  int? rol;
  int? usuarioId;
  int unreadNotifications = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    token = await SessionService.token;
    await fetchEvents();
    await _fetchUnreadNotifications();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final token = await SessionService.token;

    if (token == null || JwtDecoder.isExpired(token)) {
      await SessionService.clear();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
      return;
    }

    final decoded = JwtDecoder.decode(token);

    setState(() {
      usuarioId = decoded['usuario_id'];
      rol = decoded['rol'];
      loading = false;
    });
  }

  // ===================== EVENTS =====================
  Future<void> fetchEvents() async {
    try {
      final url = Uri.parse('http://10.0.2.2:5000/showEvents');

      final response = await http.get(
        url,
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          events = jsonData["events"] ?? [];
          filteredEvents = List.from(events);
          loading = false;
        });
      } else if (response.statusCode == 204) {
        setState(() {
          noEvents = true;
          loading = false;
        });
      } else {
        setState(() {
          error = true;
          loading = false;
        });
      }
    } catch (e) {
      debugPrint('Error cargando eventos: $e');
      setState(() {
        error = true;
        loading = false;
      });
    }
  }

  // ===================== FILTERS =====================
  void _filterEvents(String query) {
    currentQuery = query.trim();
    final q = currentQuery.toLowerCase();

    setState(() {
      filteredEvents = events.where((e) {
        final name = (e["nombre"] ?? '').toString().toLowerCase();
        final matchesQuery = q.isEmpty || name.contains(q);

        // Categorías
        bool matchesCategory = true;
        if (selectedCategories.isNotEmpty) {
          final cat = e["categoria"];
          if (cat == null) {
            matchesCategory = false;
          } else {
            // Try to match by id (if categories are stored as ids) or by label
            final selectedIds = selectedCategories
                .map((s) => eventInterestsMap[s])
                .whereType<int>()
                .toSet();
            final catInt = int.tryParse(cat.toString());
            if (selectedIds.isNotEmpty && catInt != null) {
              matchesCategory = selectedIds.contains(catInt);
            } else {
              matchesCategory = selectedCategories.contains(cat.toString());
            }
          }
        }

        // Lugares
        bool matchesPlace = true;
        if (selectedPlaces.isNotEmpty) {
          final lugar = (e["lugar"] ?? '').toString().toLowerCase();
          matchesPlace = selectedPlaces.any((p) {
            // Normalize selections like '📍Auditorio' -> 'auditorio'
            final normalized = p
                .replaceAll(RegExp(r"[^\w\s]"), '')
                .toLowerCase()
                .trim();
            return lugar.contains(normalized);
          });
        }

        // Fecha
        bool matchesDate = true;
        if (selectedDate != null) {
          try {
            final eventDate = DateTime.parse(e["fecha"]);
            matchesDate =
                eventDate.year == selectedDate!.year &&
                eventDate.month == selectedDate!.month &&
                eventDate.day == selectedDate!.day;
          } catch (_) {
            matchesDate = false;
          }
        }

        return matchesQuery && matchesCategory && matchesPlace && matchesDate;
      }).toList();
    });
  }

  void applyFilterSelection(FilterSelection f) {
    setState(() {
      selectedCategories = List.from(f.categories);
      selectedPlaces = List.from(f.locations);
      selectedDate = f.date;
    });
    _filterEvents(currentQuery);
  }

  // ===================== NOTIFICATIONS =====================
  Future<void> _fetchUnreadNotifications() async {
    final count = await NotificationService.fetchUnreadCount();
    if (!mounted) return;
    setState(() => unreadNotifications = count);
  }

  Future<void> refreshUnreadNotifications() async {
    final count = await NotificationService.fetchUnreadCount();
    if (!mounted) return;
    setState(() => unreadNotifications = count);
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    const appBarColor = Color.fromARGB(255, 173, 203, 228);

    return Scaffold(
      drawer: Builder(
        builder: (context) {
          return StudentDrawer();
        },
      ),
      body: Stack(
        children: [
          // ===== FONDO =====
          Positioned.fill(
            child: Image.asset(
              'assets/images/fondoESCOM.jpeg',
              fit: BoxFit.cover,
            ),
          ),

          // ===== CONTENIDO =====
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: appBarColor,
                elevation: 4,
                title: Text(AppLocalizations.of(context)!.homeTitle),
                centerTitle: true,
                actions: [
                  if (rol == 2)
                    IconButton(
                      icon: const Icon(Icons.qr_code),
                      onPressed: () {
                        Navigator.pushNamed(context, '/QR_scanner');
                      },
                    ),
                  IconButton(
                    icon: notificationIconWithBadge(unreadNotifications),
                    onPressed: () async {
                      await Navigator.pushNamed(
                        context,
                        '/studentNotifications',
                      );
                      refreshUnreadNotifications();
                      _init();
                    },
                  ),
                ],
              ),

              // SEARCH BAR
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
              else if (noEvents)
                const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No hay eventos disponibles',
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
                      onNotificationChanged: refreshUnreadNotifications,
                      onEventRegistered: (idEvent) {
                        // ⚡️ Filtrar la lista y refrescar UI
                        setState(() {
                          events.removeWhere(
                            (ev) => ev["id_evento"] == idEvent,
                          );
                          filteredEvents = events.where((e) {
                            final name = (e["nombre"] ?? '')
                                .toString()
                                .toLowerCase();
                            final q = currentQuery.toLowerCase();
                            return name.contains(q);
                          }).toList();
                        });
                      },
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
        child: Builder(
          builder: (contextInner) {
            final state = contextInner
                .findAncestorStateOfType<_StudentModuleState>();
            return SearchBar2(
              onChanged: (q) => state?._filterEvents(q),
              currentFilters: FilterSelection(
                categories: state?.selectedCategories,
                locations: state?.selectedPlaces,
                date: state?.selectedDate,
              ),
              onFiltersApplied: (f) => state?.applyFilterSelection(f),
            );
          },
        ),
      ),
    );
  }

  @override
  @override
  bool shouldRebuild(_) => true;
}

// ================= NOTIFICATION ICON =================

Widget notificationIconWithBadge(int unreadNotifications) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.notifications, size: 26),
      if (unreadNotifications > 0)
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: Text(
              unreadNotifications.toString(),
              style: const TextStyle(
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
