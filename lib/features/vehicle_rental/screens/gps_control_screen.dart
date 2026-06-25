import 'package:flutter/material.dart';

class GpsControlScreen extends StatelessWidget {
  final String vehicleId;
  const GpsControlScreen({super.key, required this.vehicleId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('GPS Control')), body: Center(child: Text('vehicleId: $vehicleId')));
  }
}
