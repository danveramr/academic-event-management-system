import 'package:event_zone/l10n/app_localizations.dart';
import 'package:event_zone/widgets/drawer.dart';
import 'package:flutter/material.dart';

class OrganizerEvents extends StatefulWidget {
  const OrganizerEvents({super.key});

  @override
  State<OrganizerEvents> createState() => _OrganizerEventsState();
}

class _OrganizerEventsState extends State<OrganizerEvents> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [Center(child: Text('Organizer Create Events Module'))],
      ),
      drawer: Builder(
        builder: (context) {
          return StudentDrawer();
        },
      ),
    );
  }
}
