import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';

class KameraPreviewScreen extends StatefulWidget {
  const KameraPreviewScreen({super.key});

  @override
  State<KameraPreviewScreen> createState() => _KameraPreviewScreenState();
}

class _KameraPreviewScreenState extends State<KameraPreviewScreen> {
  CameraController? _controller;

  bool _inisialisasi = true;
  bool _sedangMengambil = false;

  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _inisialisasiKamera();
  }

  Future<void> _inisialisasiKamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw CameraException(
          'NoCamera',
          'Kamera tidak ditemukan pada perangkat.',
        );
      }

      final kameraBelakang = cameras.firstWhere(
        (kamera) => kamera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        kameraBelakang,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _controller = controller;

      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _inisialisasi = false;
        _pesanError = null;
      });
    } on CameraException catch (e) {
      if (!mounted) return;

      setState(() {
        _inisialisasi = false;
        _pesanError = _pesanIzin(e);
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _inisialisasi = false;
        _pesanError = 'Kamera tidak dapat dibuka: $e';
      });
    }
  }

  String _pesanIzin(CameraException e) {
    if (e.code == 'CameraAccessDenied' ||
        e.code == 'CameraAccessDeniedWithoutPrompt') {
      return 'Izin kamera ditolak. Aktifkan izin kamera melalui Pengaturan aplikasi.';
    }

    if (e.code == 'CameraAccessRestricted') {
      return 'Akses kamera dibatasi oleh perangkat.';
    }

    return 'Terjadi masalah pada kamera: '
        '${e.description ?? e.code}';
  }

  // Mengambil foto menggunakan kamera langsung.
  Future<void> _ambilFoto() async {
    final controller = _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _sedangMengambil) {
      return;
    }

    setState(() {
      _sedangMengambil = true;
    });

    try {
      final XFile hasil = await controller.takePicture();

      if (!mounted) return;

      context.read<DokumentasiProvider>().tambahFoto(
        FotoDokumentasi.dariPath(hasil.path),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto berhasil disimpan ke galeri aplikasi.'),
        ),
      );

      Navigator.pop(context);
    } on CameraException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengambil foto: '
            '${e.description ?? e.code}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sedangMengambil = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau Kamera')),
      body: _inisialisasi
          ? const Center(child: CircularProgressIndicator())
          : _pesanError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.no_photography, size: 64),
                    const SizedBox(height: 12),
                    Text(_pesanError!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() {
                          _inisialisasi = true;
                          _pesanError = null;
                        });

                        _inisialisasiKamera();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : controller != null && controller.value.isInitialized
          ? Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(controller),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 28,
                  child: Center(
                    child: FloatingActionButton.large(
                      onPressed: _sedangMengambil ? null : _ambilFoto,
                      child: _sedangMengambil
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Icon(Icons.camera_alt, size: 32),
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: Text('Kamera belum siap.')),
    );
  }
}
