import 'package:flutter/material.dart';
import '../models/mata_kuliah.dart';
import '../services/storage_service.dart';

class FormMatkulPage extends StatefulWidget {
  final MataKuliah? matkul; // Jika null = mode Tambah, jika ada = mode Edit

  const FormMatkulPage({super.key, this.matkul});

  @override
  State<FormMatkulPage> createState() => _FormMatkulPageState();
}

class _FormMatkulPageState extends State<FormMatkulPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _jamController;
  late TextEditingController _ruanganController;
  late TextEditingController _dosenController;

  final List<String> _daftarHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  late String _hariTerpilih;
  late int _warnaIndex;

  bool get _isEdit => widget.matkul != null;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.matkul?.nama ?? '');
    _jamController =
        TextEditingController(text: widget.matkul?.jam ?? '08:00 - 10:30');
    _ruanganController =
        TextEditingController(text: widget.matkul?.ruangan ?? '');
    _dosenController = TextEditingController(text: widget.matkul?.dosen ?? '');
    _hariTerpilih = widget.matkul?.hari ?? 'Senin';
    _warnaIndex = widget.matkul?.warnaIndex ?? 0;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jamController.dispose();
    _ruanganController.dispose();
    _dosenController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final matkul = MataKuliah(
      id: widget.matkul?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      nama: _namaController.text.trim(),
      hari: _hariTerpilih,
      jam: _jamController.text.trim(),
      ruangan: _ruanganController.text.trim(),
      dosen: _dosenController.text.trim(),
      warnaIndex: _warnaIndex,
    );

    if (_isEdit) {
      await StorageService().updateMatkul(matkul);
    } else {
      await StorageService().tambahMatkul(matkul);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit
              ? 'Mata kuliah berhasil diperbarui'
              : 'Mata kuliah berhasil ditambahkan'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Mata Kuliah',
                prefixIcon: Icon(Icons.book_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _hariTerpilih,
              decoration: const InputDecoration(
                labelText: 'Hari Kuliah',
                prefixIcon: Icon(Icons.calendar_today_outlined),
                border: OutlineInputBorder(),
              ),
              items: _daftarHari
                  .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _hariTerpilih = val);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _jamController,
              decoration: const InputDecoration(
                labelText: 'Jam Kuliah (contoh: 08:00 - 10:30)',
                prefixIcon: Icon(Icons.access_time),
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _ruanganController,
              decoration: const InputDecoration(
                labelText: 'Ruangan / Lab',
                prefixIcon: Icon(Icons.room_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _dosenController,
              decoration: const InputDecoration(
                labelText: 'Nama Dosen',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 18),
            const Text(
              'Warna Label Kartu',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(MataKuliah.pilihanWarna.length, (index) {
                final warna = MataKuliah.pilihanWarna[index];
                final dipilih = index == _warnaIndex;
                return GestureDetector(
                  onTap: () => setState(() => _warnaIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: warna,
                      shape: BoxShape.circle,
                      border: dipilih
                          ? Border.all(color: Colors.black, width: 3)
                          : null,
                    ),
                    child: dipilih
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _simpan,
                icon: const Icon(Icons.save),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}