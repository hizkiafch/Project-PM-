import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mata_kuliah.dart';
import '../models/tugas.dart';
import '../services/storage_service.dart';
import 'detail_tugas_page.dart';
import 'form_matkul_page.dart';
import 'form_tugas_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final StorageService _storage = StorageService();

  final List<String> _daftarHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  late String _hariTerpilih;
  String _filterTugas = 'Semua'; // Semua, Aktif, Selesai

  @override
  void initState() {
    super.initState();
    final weekday = DateTime.now().weekday;
    _hariTerpilih = weekday <= 6 ? _daftarHari[weekday - 1] : 'Senin';
  }

  String _formatSisaWaktu(DateTime deadline, bool isSelesai) {
    if (isSelesai) return 'Selesai';
    final selisih = deadline.difference(DateTime.now());
    if (selisih.isNegative) return 'Terlewat';
    if (selisih.inHours < 24) return '${selisih.inHours} jam lagi';
    return '${selisih.inDays} hari lagi';
  }

  Color _warnaBadgeDeadline(DateTime deadline, bool isSelesai) {
    if (isSelesai) return Colors.green;
    final selisih = deadline.difference(DateTime.now());
    if (selisih.isNegative) return Colors.red.shade700;
    if (selisih.inHours < 24) return Colors.orange.shade800;
    return Colors.indigo;
  }

  @override
  Widget build(BuildContext context) {
    final tanggalHariIni = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return AnimatedBuilder(
      animation: _storage,
      builder: (context, _) {
        final matkulHariIni = _storage.daftarMatkul
            .where((m) => m.hari == _hariTerpilih)
            .toList();

        final semuaTugas = _storage.daftarTugas;
        final jumlahAktif = semuaTugas.where((t) => !t.isSelesai).length;

        final List<Tugas> tugasTampil = semuaTugas.where((t) {
          if (_filterTugas == 'Aktif') return !t.isSelesai;
          if (_filterTugas == 'Selesai') return t.isSelesai;
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: const Text(
              'TugasKu',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. KARTU RINGKASAN
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo.shade700, Colors.indigo.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tanggalHariIni,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ringkasan Kuliah & Tugas',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildStatChip(
                            Icons.class_outlined,
                            '${matkulHariIni.length} Kelas ($_hariTerpilih)',
                          ),
                          const SizedBox(width: 12),
                          _buildStatChip(
                            Icons.assignment_late_outlined,
                            '$jumlahAktif Tugas Aktif',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 2. JADWAL MATA KULIAH PER HARI
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Jadwal Kuliah',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const FormMatkulPage()),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Matkul'),
                    ),
                  ],
                ),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _daftarHari.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final hari = _daftarHari[index];
                      final isSelected = hari == _hariTerpilih;
                      return ChoiceChip(
                        label: Text(hari),
                        selected: isSelected,
                        selectedColor: Colors.indigo.shade100,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.indigo.shade900
                              : Colors.black87,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (_) =>
                            setState(() => _hariTerpilih = hari),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                if (matkulHariIni.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Tidak ada jadwal kuliah pada hari ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  SizedBox(
                    height: 138,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: matkulHariIni.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final MataKuliah matkul = matkulHariIni[index];
                        return GestureDetector(
                          onTap: () {
                            // Navigasi ke halaman Edit Mata Kuliah
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FormMatkulPage(matkul: matkul),
                              ),
                            );
                          },
                          child: Container(
                            width: 240,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border(
                                left:
                                    BorderSide(color: matkul.warna, width: 5),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.access_time,
                                            size: 14, color: matkul.warna),
                                        const SizedBox(width: 4),
                                        Text(
                                          matkul.jam,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: matkul.warna,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Icon(Icons.edit,
                                        size: 14, color: Colors.grey.shade400),
                                  ],
                                ),
                                Text(
                                  matkul.nama,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ruang: ${matkul.ruangan}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700),
                                    ),
                                    Text(
                                      matkul.dosen,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 24),

                // 3. DAFTAR TUGAS & FILTER STATUS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Tugas',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: ['Semua', 'Aktif', 'Selesai'].map((status) {
                        final selected = _filterTugas == status;
                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ChoiceChip(
                            label: Text(status,
                                style: const TextStyle(fontSize: 12)),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _filterTugas = status),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (tugasTampil.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Tidak ada tugas pada kategori ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tugasTampil.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tugas = tugasTampil[index];
                      final badgeColor =
                          _warnaBadgeDeadline(tugas.deadline, tugas.isSelesai);

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () {
                            // Navigasi ke Halaman Detail Tugas (Read, Update, Delete)
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetailTugasPage(tugasId: tugas.id),
                              ),
                            );
                          },
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          leading: Checkbox(
                            value: tugas.isSelesai,
                            activeColor: Colors.indigo,
                            onChanged: (val) => _storage.toggleSelesaiTugas(
                                tugas.id, val ?? false),
                          ),
                          title: Text(
                            tugas.judul,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: tugas.isSelesai
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: tugas.isSelesai
                                  ? Colors.grey
                                  : Colors.black87,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tugas.mataKuliah,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color:
                                            badgeColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _formatSisaWaktu(
                                            tugas.deadline, tugas.isSelesai),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: badgeColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      DateFormat('dd MMM, HH:mm')
                                          .format(tugas.deadline),
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              tugas.pengingatAktif
                                  ? Icons.notifications_active
                                  : Icons.notifications_off_outlined,
                              color: tugas.isSelesai
                                  ? Colors.grey.shade300
                                  : (tugas.pengingatAktif
                                      ? Colors.amber.shade800
                                      : Colors.grey),
                            ),
                            onPressed: tugas.isSelesai
                                ? null
                                : () =>
                                    _storage.togglePengingatTugas(tugas.id),
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 75),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              // Navigasi ke Halaman Form Tambah Tugas
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormTugasPage()),
              );
            },
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Tugas'),
          ),
        );
      },
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}