import 'package:flutter/material.dart';

class SearchBar2 extends StatefulWidget {
  const SearchBar2({super.key, this.onChanged});

  final ValueChanged<String>? onChanged;

  @override
  State<SearchBar2> createState() => _SearchBar2State();
}

class _SearchBar2State extends State<SearchBar2> {
  bool categorySelected = false;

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
              IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
              Expanded(
                child: SizedBox(
                  height: 100,

                  child: TextField(
                    controller: searchbarController,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      isDense: true,

                      prefixIcon: const Icon(Icons.search, size: 18),
                      hintText: 'Busca un evento',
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
