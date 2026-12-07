import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tugas.dart';
import '../services/storage_service.dart';
import 'form_tugas_page.dart';

class DetailTugasPage extends StatelessWidget {
  final int tugasId;

  const DetailTugasPage({super.key, required this.tugasId});

  Future<void> _konfirmasiHapus(BuildContext context, Tugas tugas) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text('Yakin ingin menghapus "${tugas.judul}"?'),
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
      await StorageService().hapusTugas(tugas.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tugas berhasil dihapus')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();

    return AnimatedBuilder(
      animation: storage,
      builder: (context, _) {
        final index = storage.daftarTugas.indexWhere((t) => t.id == tugasId);
        if (index == -1) {
          return const Scaffold(body: Center(child: Text('Tugas tidak ditemukan')));
        }
        final tugas = storage.daftarTugas[index];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Tugas'),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Edit Tugas',
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormTugasPage(tugas: tugas),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Hapus Tugas',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _konfirmasiHapus(context, tugas),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: tugas.isSelesai
                        ? Colors.green.shade100
                        : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tugas.isSelesai ? 'SELESAI' : 'BELUM SELESAI',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: tugas.isSelesai
                          ? Colors.green.shade900
                          : Colors.orange.shade900,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tugas.judul,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.school, size: 18, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Text(
                      tugas.mataKuliah,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 18, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      'Tenggat: ${DateFormat('EEEE, dd MMM yyyy • HH:mm').format(tugas.deadline)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                const Divider(height: 32),
                const Text(
                  'Deskripsi / Catatan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  tugas.deskripsi.isEmpty
                      ? 'Tidak ada catatan tambahan.'
                      : tugas.deskripsi,
                  style: TextStyle(
                      fontSize: 14, color: Colors.grey.shade800, height: 1.5),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          tugas.isSelesai ? Colors.grey.shade700 : Colors.green,
                    ),
                    onPressed: () {
                      storage.toggleSelesaiTugas(tugas.id, !tugas.isSelesai);
                    },
                    icon: Icon(
                        tugas.isSelesai ? Icons.undo : Icons.check_circle),
                    label: Text(tugas.isSelesai
                        ? 'Tandai Belum Selesai'
                        : 'Tandai Tugas Selesai'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}