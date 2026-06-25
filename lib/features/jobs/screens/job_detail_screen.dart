import 'package:flutter/material.dart';

class JobDetailScreen extends StatelessWidget {
  final String id;
  const JobDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Job Detail')), body: Center(child: Text('id: $id')));
  }
}
