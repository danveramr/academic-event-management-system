import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';

class Notification2 extends StatelessWidget {
  const Notification2({
    super.key,
    required this.title,
    this.description,
    this.createdAt,
  });

  final String title;
  final String? description;
  final DateTime? createdAt;

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: InkWell(
        onTap: () {},
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.primary,

            //borderRadius: BorderRadius.circular(8),
            border: BoxBorder.all(color: Colors.black),
          ),
          child: ListTile(
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: description != null ? Text(description!) : null,
            trailing: Text(_formatTime(createdAt)),
          ),
        ),
      ),
    );
  }
}
