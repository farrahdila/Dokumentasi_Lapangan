/// Model data untuk satu foto dokumentasi lapangan.
class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String judul;
  final DateTime waktuAmbil;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    required this.judul,
    required this.waktuAmbil,
  });

  /// Membuat data foto baru dari path.
  factory FotoDokumentasi.dariPath(String pathFoto) {
    final sekarang = DateTime.now();

    return FotoDokumentasi(
      id: sekarang.microsecondsSinceEpoch.toString(),
      pathFoto: pathFoto,
      judul: 'Foto ${_formatTanggal(sekarang)}',
      waktuAmbil: sekarang,
    );
  }

  /// Format tanggal pengambilan foto.
  String get waktuFormat => _formatTanggal(waktuAmbil);

  /// Waktu pengambilan foto.
  DateTime get waktu => waktuAmbil;

  static String _formatTanggal(DateTime waktu) {
    String dua(int nilai) => nilai.toString().padLeft(2, '0');

    return '${dua(waktu.day)}-${dua(waktu.month)}-${waktu.year} '
        '${dua(waktu.hour)}:${dua(waktu.minute)}';
  }

  /// Mengubah sebagian data foto.
  FotoDokumentasi copyWith({
    String? id,
    String? pathFoto,
    String? judul,
    DateTime? waktuAmbil,
  }) {
    return FotoDokumentasi(
      id: id ?? this.id,
      pathFoto: pathFoto ?? this.pathFoto,
      judul: judul ?? this.judul,
      waktuAmbil: waktuAmbil ?? this.waktuAmbil,
    );
  }
}
