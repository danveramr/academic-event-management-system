import 'package:event_zone/core/colors.dart';
import 'package:event_zone/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:event_zone/screens/modules/student/student.dart';

class SearchBar2 extends StatefulWidget {
  const SearchBar2({
    super.key,
    this.onChanged,
    this.currentFilters,
    this.onFiltersApplied,
  });

  final ValueChanged<String>? onChanged;
  final FilterSelection? currentFilters;
  final ValueChanged<FilterSelection>? onFiltersApplied;

  @override
  State<SearchBar2> createState() => _SearchBar2State();
}

class _SearchBar2State extends State<SearchBar2> {
  final searchbarController = TextEditingController();

  @override
  void dispose() {
    searchbarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = const Color.fromARGB(255, 173, 203, 228);
    return Material(
      color: color,
      elevation: 4,
      surfaceTintColor: color,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  showModalBottomSheet<FilterSelection>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => SizedBox(
                      height: MediaQuery.of(context).size.height * 0.83,
                      child: FilterBottomSheet(initial: widget.currentFilters),
                    ),
                  ).then((filters) {
                    if (filters != null) {
                      widget.onFiltersApplied?.call(filters);
                    }
                  });
                },
                icon: const Icon(Icons.more_vert),
              ),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: searchbarController,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search, size: 18),
                      hintText: AppLocalizations.of(context)!.searchbar,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                      widget.onChanged?.call(value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class FilterSelection {
  final List<String> categories;
  final List<String> locations;
  final DateTime? date;

  FilterSelection({
    List<String>? categories,
    List<String>? locations,
    this.date,
  }) : categories = categories ?? [],
       locations = locations ?? [];
}

class FilterBottomSheet extends StatefulWidget {
  final FilterSelection? initial;

  const FilterBottomSheet({super.key, this.initial});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late List<String> selectedCategories;
  late List<String> selectedPlaces;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedCategories = List.from(widget.initial?.categories ?? []);
    selectedPlaces = List.from(widget.initial?.locations ?? []);
    selectedDate = widget.initial?.date;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Material(
            color: AppColors.primary,
            child: Navigator(
              initialRoute: '/main',
              onGenerateRoute: (settings) {
                switch (settings.name) {
                  case '/main':
                    return MaterialPageRoute(
                      builder: (_) => _FilterMain(
                        selectedCategories: selectedCategories,
                        selectedPlaces: selectedPlaces,
                        selectedDate: selectedDate,
                        onOpenCategories: (ctx) async {
                          final result = await Navigator.of(ctx)
                              .push<List<String>>(
                                MaterialPageRoute(
                                  builder: (c) => _CategoriesScreen(
                                    initialSelected: selectedCategories,
                                  ),
                                ),
                              );
                          if (result != null) {
                            setState(() => selectedCategories = result);
                          }
                        },
                        onOpenLocation: (ctx) async {
                          final result = await Navigator.of(ctx)
                              .push<List<String>>(
                                MaterialPageRoute(
                                  builder: (c) => _LocationScreen(
                                    initialSelected: selectedPlaces,
                                  ),
                                ),
                              );
                          if (result != null) {
                            setState(() => selectedPlaces = result);
                          }
                        },
                        onDateChanged: (d) => setState(() => selectedDate = d),
                        onReset: () {
                          setState(() {
                            selectedCategories.clear();
                            selectedPlaces.clear();
                            selectedDate = null;
                          });
                        },
                      ),
                    );
                  default:
                    return null;
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterMain extends StatelessWidget {
  final List<String> selectedCategories;
  final List<String> selectedPlaces;
  final DateTime? selectedDate;
  final Future<void> Function(BuildContext) onOpenCategories;
  final Future<void> Function(BuildContext) onOpenLocation;
  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback onReset;

  const _FilterMain({
    required this.selectedCategories,
    required this.selectedPlaces,
    required this.selectedDate,
    required this.onOpenCategories,
    required this.onOpenLocation,
    required this.onDateChanged,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// INDICADOR
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.filter_alt_outlined),
                const Text(
                  'Filtros',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            /// CATEGORÍAS
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onOpenCategories(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Categorías',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Incluye hasta 5 categorías'),
                        ],
                      ),
                      Row(
                        children: [
                          selectedCategories.isNotEmpty
                              ? Text(selectedCategories.join(', '))
                              : const Text('Ninguno'),
                          const Icon(Icons.arrow_right),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// UBICACIÓN
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onOpenLocation(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Ubicación',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Elige la ubicación deseada'),
                        ],
                      ),
                      Row(
                        children: [
                          selectedPlaces.isNotEmpty
                              ? Text(selectedPlaces.join(', '))
                              : const Text('Ninguno'),
                          const Icon(Icons.arrow_right),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// FECHA
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fecha',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.filter,
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: CalendarDatePicker(
                    initialDate: selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    onDateChanged: onDateChanged,
                  ),
                ),
              ],
            ),

            const Spacer(),

            /// BOTONES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ActionButton(
                  label: 'Reiniciar',
                  icon: Icons.replay_outlined,
                  color: const Color(0xFF9A9A9A),
                  onPressed: onReset,
                ),
                _ActionButton(
                  label: 'Aplicar filtros',
                  color: AppColors.filter,
                  onPressed: () {
                    final filters = FilterSelection(
                      categories: List.from(selectedCategories),
                      locations: List.from(selectedPlaces),
                      date: selectedDate,
                    );
                    Navigator.of(context, rootNavigator: true).pop(filters);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesScreen extends StatefulWidget {
  final List<String> initialSelected;

  const _CategoriesScreen({Key? key, this.initialSelected = const []})
    : super(key: key);

  @override
  State<_CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<_CategoriesScreen> {
  late Set<String> selectedInterests;

  @override
  void initState() {
    super.initState();
    selectedInterests = widget.initialSelected.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: const Text('Categorías'),
        backgroundColor: AppColors.primary,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, selectedInterests.toList()),
            child: const Text('Confirmar'),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: eventInterests.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final item = eventInterests[i];
                    final isSelected = selectedInterests.contains(item);

                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        setState(() {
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
                              const Icon(Icons.check, color: Colors.blue),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationScreen extends StatefulWidget {
  final List<String> initialSelected;

  const _LocationScreen({Key? key, this.initialSelected = const []})
    : super(key: key);

  @override
  State<_LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<_LocationScreen> {
  late Set<String> selectedPlaces;

  @override
  void initState() {
    super.initState();
    selectedPlaces = widget.initialSelected.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: const Text('Ubicación'),
        backgroundColor: AppColors.primary,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, selectedPlaces.toList()),
            child: const Text('Confirmar'),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: places.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final item = places[i];
                    final isSelected = selectedPlaces.contains(item);

                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedPlaces.remove(item);
                          } else {
                            selectedPlaces.add(item);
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
                              const Icon(Icons.check, color: Colors.blue),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.45,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.black),
                const SizedBox(width: 8),
              ],
              Text(label, style: const TextStyle(color: Colors.black)),
            ],
          ),
        ),
      ),
    );
  }
}
