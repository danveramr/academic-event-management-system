import 'package:flutter/material.dart';

class Interest extends StatelessWidget {
  final String interest;
  const Interest({super.key, required this.interest});

  @override
  Widget build(BuildContext context) {
    return Text(
      interest,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 10),
    );
  }
}
