import 'package:flutter/foundation.dart';

import '../models/foto_dokumentasi.dart';
import '../services/kamera_service.dart';

/// State galeri foto dokumentasi.
class DokumentasiProvider extends ChangeNotifier {
  DokumentasiProvider({KameraService? kameraService})
    : _kameraService = kameraService ?? KameraService();

  final KameraService _kameraService;
  final List<FotoDokumentasi> _daftarFoto = [];

  bool _sedangMemuat = false;

  List<FotoDokumentasi> get daftarFoto => List.unmodifiable(_daftarFoto);

  bool get sedangMemuat => _sedangMemuat;

  bool get kosong => _daftarFoto.isEmpty;

  /// Mengambil foto dari kamera.
  Future<bool> tambahDariKamera() async {
    return _tambahFoto(_kameraService.ambilDariKamera);
  }

  /// Memilih foto dari galeri.
  Future<bool> tambahDariGaleri() async {
    return _tambahFoto(_kameraService.pilihDariGaleri);
  }

  /// Menambahkan foto hasil kamera atau galeri.
  Future<bool> _tambahFoto(Future<String?> Function() ambilFoto) async {
    _sedangMemuat = true;
    notifyListeners();

    try {
      final pathFoto = await ambilFoto();

      if (pathFoto == null) return false;

      _daftarFoto.insert(0, FotoDokumentasi.dariPath(pathFoto));

      return true;
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Menambahkan foto dari sumber lain.
  void tambahFoto(FotoDokumentasi foto) {
    _daftarFoto.insert(0, foto);
    notifyListeners();
  }

  /// Menghapus satu foto berdasarkan ID.
  void hapusFoto(String id) {
    _daftarFoto.removeWhere((foto) => foto.id == id);
    notifyListeners();
  }

  /// Menghapus beberapa foto sekaligus.
  void hapusBanyak(Set<String> ids) {
    _daftarFoto.removeWhere((foto) => ids.contains(foto.id));
    notifyListeners();
  }

  /// Mengubah judul foto.
  void ubahJudul(String id, String judulBaru) {
    final indeks = _daftarFoto.indexWhere((foto) => foto.id == id);

    if (indeks == -1) {
      debugPrint('Foto tidak ditemukan: $id');
      return;
    }

    _daftarFoto[indeks] = _daftarFoto[indeks].copyWith(judul: judulBaru);

    debugPrint('Judul berhasil diperbarui: $judulBaru');

    notifyListeners();
  }
}
