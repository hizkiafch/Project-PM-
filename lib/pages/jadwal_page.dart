import 'package:flutter/material.dart';
import '../models/mata_kuliah.dart';
import '../services/storage_service.dart';
import 'form_matkul_page.dart';

class JadwalPage extends StatelessWidget {
  const JadwalPage({super.key});

  Future<void> _konfirmasiHapus(BuildContext context, MataKuliah matkul) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text('Yakin ingin menghapus jadwal "${matkul.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true && context.mounted) {
      await StorageService().hapusMatkul(matkul.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mata kuliah dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    const urutanHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Kelola Jadwal Kuliah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: AnimatedBuilder(
        animation: storage,
        builder: (context, _) {
          final semuaMatkul = [...storage.daftarMatkul];
          semuaMatkul.sort((a, b) => urutanHari
              .indexOf(a.hari)
              .compareTo(urutanHari.indexOf(b.hari)));

          if (semuaMatkul.isEmpty) {
            return const Center(
              child: Text('Belum ada jadwal mata kuliah. Tekan + untuk menambah.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: semuaMatkul.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final matkul = semuaMatkul[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    left: BorderSide(color: matkul.warna, width: 6),
                  ),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  title: Text(
                    matkul.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${matkul.hari} • ${matkul.jam}',
                        style: TextStyle(
                            color: matkul.warna, fontWeight: FontWeight.w600),
                      ),
                      Text('Ruang: ${matkul.ruangan} | ${matkul.dosen}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined,
                            color: Colors.indigo),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormMatkulPage(matkul: matkul),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _konfirmasiHapus(context, matkul),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormMatkulPage()),
          );
        },
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Matkul'),
      ),
    );
  }
}