import 'dart:io';

import 'package:flutter/material.dart';

import '../models/foto_dokumentasi.dart';

class DetailFotoScreen extends StatefulWidget {
  const DetailFotoScreen({super.key, required this.foto, required String pathFoto});

  final FotoDokumentasi foto;

  @override
  State<DetailFotoScreen> createState() => _DetailFotoScreenState();
}

class _DetailFotoScreenState extends State<DetailFotoScreen> {
  bool _tampilkanWatermark = true;

  @override
  Widget build(BuildContext context) {
    final foto = widget.foto;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Foto'),
        actions: [
          IconButton(
            tooltip: _tampilkanWatermark
                ? 'Sembunyikan keterangan'
                : 'Tampilkan keterangan',
            icon: Icon(
              _tampilkanWatermark ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                _tampilkanWatermark = !_tampilkanWatermark;
              });
            },
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(foto.pathFoto),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) {
                  return const Center(
                    child: Icon(Icons.broken_image, size: 72),
                  );
                },
              ),
              if (_tampilkanWatermark)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    color: Colors.black54,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          foto.judul,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Diambil: ${foto.waktuFormat}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
