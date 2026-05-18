import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String pesan;
  const EmptyStateWidget({super.key, required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined, 
            size: 100, 
            color: Colors.grey.withValues(alpha: 0.5), // Diperbarui ke standar Flutter terbaru
          ),
          const SizedBox(height: 20),
          Text(
            pesan,
            style: const TextStyle(color: Colors.grey, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}