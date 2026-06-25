import 'package:flutter/material.dart';

class EventDetailScreen extends StatelessWidget {
  final String id;
  const EventDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Event Detail')), body: Center(child: Text('id: $id')));
  }
}
