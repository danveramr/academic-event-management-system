import 'package:event_zone/core/colors.dart';
import 'package:flutter/material.dart';

class CreateEvents extends StatelessWidget {
  const CreateEvents({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Creación de eventos'),
        backgroundColor: AppColors.primary,
      ),
      body: Center(
        child: InkWell(
          onTap: () {},
          child: Container(
            height: 300,
            width: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.black, // color del contorno
                width: 2, // grosor del contorno
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, size: 100),
                Text('Crear nuevo evento', style: TextStyle(fontSize: 20)),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.primary,
    );
  }
}
