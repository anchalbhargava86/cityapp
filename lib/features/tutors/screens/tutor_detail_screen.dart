import 'package:flutter/material.dart';

class TutorDetailScreen extends StatelessWidget {
  final String id;
  const TutorDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Tutor Detail')), body: Center(child: Text('id: $id')));
  }
}
