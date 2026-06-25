import 'package:flutter/material.dart';

class ShopDetailScreen extends StatelessWidget {
  final String id;
  const ShopDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Shop')), body: Center(child: Text('id: $id')));
  }
}
