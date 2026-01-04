import 'dart:convert';

import 'package:event_zone/core/colors.dart';
import 'package:event_zone/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AssistantList extends StatefulWidget {
  final Map<String, dynamic> event;

  const AssistantList({super.key, required this.event});

  @override
  State<AssistantList> createState() => _AssistantListState();
}

class _AssistantListState extends State<AssistantList> {
  List<dynamic> assistants = [];
  String? token;
  bool loading = true;

  Future<void> _fetchAssistants() async {
    token = await SessionService.token;

    try {
      if (token == null) throw Exception('Token no encontrado');

      final url = Uri.parse(
        'http://10.0.2.2:5000/fetchAssistants?event_id=${widget.event['id_evento']}',
      );

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          assistants = jsonData['assistants'] ?? [];
          loading = false;
        });
      } else if (response.statusCode == 401) {
        await SessionService.clear();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      } else {
        throw Exception('Error obteniendo asistentes');
      }
    } catch (e) {
      debugPrint('Error: $e');
      setState(() {
        loading = false;
        assistants = [];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchAssistants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: const Text('Lista de asistencia'),
        backgroundColor: AppColors.primary,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : assistants.isEmpty
          ? const Center(child: Text('No hay asistentes registrados'))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
                  child: Text('Total de asistentes: ${assistants.length}'),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: assistants.length,
                    itemBuilder: (context, index) {
                      final assistant = assistants[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundImage: NetworkImage(
                              'http://10.0.2.2:5000/assistantImage/${assistant['id']}',
                            ),
                            backgroundColor: Colors.grey.shade300,
                          ),
                          title: Text(
                            '${assistant['nombre']} ${assistant['apellidoP']} ${assistant['apellidoM']}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(assistant['boleta']),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
