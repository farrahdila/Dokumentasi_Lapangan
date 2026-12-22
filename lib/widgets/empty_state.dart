import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 72,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada foto dokumentasi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Ambil foto menggunakan kamera atau pilih dari galeri.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}