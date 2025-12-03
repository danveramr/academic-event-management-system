import 'package:flutter/material.dart';

class SearchBar2 extends StatefulWidget {
  const SearchBar2({super.key});

  @override
  State<SearchBar2> createState() => _SearchBar2State();
}

class _SearchBar2State extends State<SearchBar2> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: TextField(
        onChanged: (text) {
          setState(() {});
        },
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Busca un evento',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        ),
      ),
    );
  }
}
