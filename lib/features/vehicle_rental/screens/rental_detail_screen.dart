import 'package:flutter/material.dart';

class RentalDetailScreen extends StatelessWidget {
  final String id;
  const RentalDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Vehicle Detail')), body: Center(child: Text('id: $id')));
  }
}
