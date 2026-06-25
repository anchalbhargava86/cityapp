import 'package:flutter/material.dart';

class ItemDetailScreen extends StatelessWidget {
  final String id;
  const ItemDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Item Detail')), body: Center(child: Text('id: $id')));
  }
}
