import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';
import '../widgets/empty_state.dart';
import '../widgets/foto_card.dart';
import 'detail_foto_screen.dart';
import 'kamera_preview_screen.dart';

/// Layar utama: galeri foto dokumentasi lapangan.
class GaleriScreen extends StatefulWidget {
  const GaleriScreen({super.key});

  @override
  State<GaleriScreen> createState() => _GaleriScreenState();
}

class _GaleriScreenState extends State<GaleriScreen> {
  final TextEditingController _searchController = TextEditingController();

  final Set<String> _fotoTerpilih = {};

  String _kataKunci = '';
  String _pengurutan = 'Terbaru';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sedangMemuat = context.watch<DokumentasiProvider>().sedangMemuat;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _fotoTerpilih.isEmpty
              ? 'Dokumentasi Lapangan'
              : '${_fotoTerpilih.length} foto dipilih',
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (_fotoTerpilih.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Hapus foto terpilih',
              onPressed: _hapusFotoTerpilih,
            ),
          if (_fotoTerpilih.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Batal memilih',
              onPressed: () {
                setState(() => _fotoTerpilih.clear());
              },
            ),
        ],
      ),

      body: Consumer<DokumentasiProvider>(
        builder: (context, provider, child) {
          final daftarFoto = _filterDanUrutkan(provider.daftarFoto);

          if (provider.kosong) {
            return const EmptyState();
          }

          return Column(
            children: [
              _buildPencarian(),
              _buildPengurutan(),

              Expanded(
                child: daftarFoto.isEmpty
                    ? const Center(child: Text('Foto tidak ditemukan'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.85,
                            ),
                        itemCount: daftarFoto.length,
                        itemBuilder: (context, indeks) {
                          final foto = daftarFoto[indeks];

                          return _itemGaleri(context, provider, foto);
                        },
                      ),
              ),
            ],
          );
        },
      ),

      floatingActionButton: _fotoTerpilih.isNotEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              onPressed: sedangMemuat
                  ? null
                  : () => _tampilkanPilihanSumber(context),
              tooltip: 'Tambah foto',
              child: sedangMemuat
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Icon(Icons.add_a_photo),
            ),
    );
  }

  // LATIHAN 3: Pencarian foto.
  Widget _buildPencarian() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari foto...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _kataKunci.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _kataKunci = '');
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: (value) {
          setState(() => _kataKunci = value.toLowerCase());
        },
      ),
    );
  }

  // LATIHAN 3: Pengurutan foto.
  Widget _buildPengurutan() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.sort, color: Colors.deepPurple),
          const SizedBox(width: 8),
          const Text('Urutkan:'),
          const SizedBox(width: 12),
          DropdownButton<String>(
            value: _pengurutan,
            items: const [
              DropdownMenuItem(value: 'Terbaru', child: Text('Terbaru')),
              DropdownMenuItem(value: 'Terlama', child: Text('Terlama')),
              DropdownMenuItem(value: 'Judul A-Z', child: Text('Judul A-Z')),
              DropdownMenuItem(value: 'Judul Z-A', child: Text('Judul Z-A')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _pengurutan = value);
              }
            },
          ),
        ],
      ),
    );
  }

  List<FotoDokumentasi> _filterDanUrutkan(List<FotoDokumentasi> daftar) {
    final hasil = daftar.where((foto) {
      return foto.judul.toLowerCase().contains(_kataKunci);
    }).toList();

    hasil.sort((a, b) {
      switch (_pengurutan) {
        case 'Terlama':
          return a.waktu.compareTo(b.waktu);
        case 'Judul A-Z':
          return a.judul.compareTo(b.judul);
        case 'Judul Z-A':
          return b.judul.compareTo(a.judul);
        default:
          return b.waktu.compareTo(a.waktu);
      }
    });

    return hasil;
  }

  Widget _itemGaleri(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    final terpilih = _fotoTerpilih.contains(foto.id);

    return GestureDetector(
      onTap: () {
        if (_fotoTerpilih.isNotEmpty) {
          _togglePilihan(foto.id);
        } else {
          _bukaDetail(context, foto);
        }
      },
      onLongPress: () {
        if (_fotoTerpilih.isNotEmpty) {
          _togglePilihan(foto.id);
        } else {
          _tampilkanOpsi(context, provider, foto);
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: FotoCard(
              foto: foto,
              onTap: () {
                if (_fotoTerpilih.isNotEmpty) {
                  _togglePilihan(foto.id);
                } else {
                  _bukaDetail(context, foto);
                }
              },
              onLongPress: () {
                if (_fotoTerpilih.isNotEmpty) {
                  _togglePilihan(foto.id);
                } else {
                  _tampilkanOpsi(context, provider, foto);
                }
              },
            ),
          ),

          if (terpilih)
            Positioned(
              top: 8,
              right: 8,
              child: CircleAvatar(
                backgroundColor: Colors.deepPurple,
                radius: 15,
                child: const Icon(Icons.check, color: Colors.white, size: 18),
              ),
            ),
        ],
      ),
    );
  }

  // LATIHAN 2: Memilih beberapa foto.
  void _togglePilihan(String id) {
    setState(() {
      if (_fotoTerpilih.contains(id)) {
        _fotoTerpilih.remove(id);
      } else {
        _fotoTerpilih.add(id);
      }
    });
  }

  Future<void> _hapusFotoTerpilih() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto'),
        content: Text('Hapus ${_fotoTerpilih.length} foto yang dipilih?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true && mounted) {
      final jumlah = _fotoTerpilih.length;

      context.read<DokumentasiProvider>().hapusBanyak(_fotoTerpilih);

      setState(() => _fotoTerpilih.clear());

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$jumlah foto berhasil dihapus')));
    }
  }

  // Membuka detail foto.
  void _bukaDetail(BuildContext context, FotoDokumentasi foto) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailFotoScreen(foto: foto, pathFoto: foto.pathFoto),
      ),
    );
  }

  // LATIHAN 1: Dialog konfirmasi hapus satu foto.
  Future<bool> _konfirmasiHapus(
    BuildContext context,
    FotoDokumentasi foto,
  ) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto'),
        content: Text('Hapus foto "${foto.judul}" dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    return hasil ?? false;
  }

  void _tampilkanOpsi(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Ubah Judul'),
              onTap: () {
                Navigator.pop(sheetContext);
                _dialogUbahJudul(context, provider, foto);
              },
            ),
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('Lihat Detail'),
              onTap: () {
                Navigator.pop(sheetContext);
                _bukaDetail(context, foto);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_box),
              title: const Text('Pilih Foto'),
              onTap: () {
                Navigator.pop(sheetContext);
                _togglePilihan(foto.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Hapus Foto'),
              onTap: () async {
                Navigator.pop(sheetContext);

                final yakin = await _konfirmasiHapus(context, foto);

                if (yakin && mounted) {
                  provider.hapusFoto(foto.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // LATIHAN 1: Mengubah judul foto.
  Future<void> _dialogUbahJudul(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) async {
    final judulBaru = await showDialog<String>(
      context: context,
      builder: (_) => _DialogEditJudul(judulAwal: foto.judul),
    );

    if (judulBaru != null && mounted) {
      provider.ubahJudul(foto.id, judulBaru);
    }
  }

  // LATIHAN 4: Memilih sumber foto.
  void _tampilkanPilihanSumber(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _tambahFoto(context, dariKamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                _tambahFoto(context, dariKamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Buka Preview Kamera'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const KameraPreviewScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _tambahFoto(
    BuildContext context, {
    required bool dariKamera,
  }) async {
    final status = dariKamera ? await mintaIzinKamera() : StatusIzin.diizinkan;

    if (!context.mounted) return;

    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin ditolak. Aktifkan izin untuk melanjutkan.'),
        ),
      );
      return;
    }

    if (status == StatusIzin.ditolakPermanen) {
      await _tampilkanDialogPengaturan(context);
      return;
    }

    final provider = context.read<DokumentasiProvider>();

    if (dariKamera) {
      await provider.tambahDariKamera();
    } else {
      await provider.tambahDariGaleri();
    }
  }

  Future<void> _tampilkanDialogPengaturan(BuildContext context) async {
    final buka = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Diperlukan'),
        content: const Text(
          'Izin kamera/galeri ditolak permanen. '
          'Aktifkan izin melalui Pengaturan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Nanti'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );

    if (buka == true) {
      await bukaPengaturanAplikasi();
    }
  }
}

/// Dialog edit judul dengan controller yang dikelola sendiri.
class _DialogEditJudul extends StatefulWidget {
  final String judulAwal;

  const _DialogEditJudul({required this.judulAwal});

  @override
  State<_DialogEditJudul> createState() => _DialogEditJudulState();
}

class _DialogEditJudulState extends State<_DialogEditJudul> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.judulAwal);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Judul Foto'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Judul Foto',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final judul = _controller.text.trim();

            if (judul.isNotEmpty) {
              Navigator.pop(context, judul);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
