import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tugas.dart';
import '../services/storage_service.dart';

class FormTugasPage extends StatefulWidget {
  final Tugas? tugas; // Null = Tambah, Ada = Edit

  const FormTugasPage({super.key, this.tugas});

  @override
  State<FormTugasPage> createState() => _FormTugasPageState();
}

class _FormTugasPageState extends State<FormTugasPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _judulController;
  late TextEditingController _deskripsiController;
  late String _matkulTerpilih;
  late DateTime _deadlineTerpilih;
  late bool _pengingatAktif;

  bool get _isEdit => widget.tugas != null;

  @override
  void initState() {
    super.initState();
    final daftarMatkul = StorageService().daftarMatkul;
    final opsiMatkul = daftarMatkul.map((m) => m.nama).toList();

    _judulController = TextEditingController(text: widget.tugas?.judul ?? '');
    _deskripsiController =
        TextEditingController(text: widget.tugas?.deskripsi ?? '');
    _deadlineTerpilih =
        widget.tugas?.deadline ?? DateTime.now().add(const Duration(days: 1));
    _pengingatAktif = widget.tugas?.pengingatAktif ?? true;

    if (widget.tugas != null && opsiMatkul.contains(widget.tugas!.mataKuliah)) {
      _matkulTerpilih = widget.tugas!.mataKuliah;
    } else if (opsiMatkul.isNotEmpty) {
      _matkulTerpilih = opsiMatkul.first;
    } else {
      _matkulTerpilih = 'Umum';
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihWaktuDeadline() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _deadlineTerpilih,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (tanggal != null && mounted) {
      final jam = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_deadlineTerpilih),
      );
      if (jam != null) {
        setState(() {
          _deadlineTerpilih = DateTime(
            tanggal.year,
            tanggal.month,
            tanggal.day,
            jam.hour,
            jam.minute,
          );
        });
      }
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final tugas = Tugas(
      id: widget.tugas?.id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      judul: _judulController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      mataKuliah: _matkulTerpilih,
      deadline: _deadlineTerpilih,
      isSelesai: widget.tugas?.isSelesai ?? false,
      pengingatAktif: _pengingatAktif,
    );

    if (_isEdit) {
      await StorageService().updateTugas(tugas);
    } else {
      await StorageService().tambahTugas(tugas);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit
              ? 'Tugas berhasil diperbarui'
              : 'Tugas disimpan & pengingat dijadwalkan'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opsiMatkul =
        StorageService().daftarMatkul.map((m) => m.nama).toSet().toList();
    if (!opsiMatkul.contains(_matkulTerpilih)) {
      opsiMatkul.add(_matkulTerpilih);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Tugas' : 'Tambah Tugas Baru'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judulController,
              decoration: const InputDecoration(
                labelText: 'Judul Tugas',
                prefixIcon: Icon(Icons.assignment_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _matkulTerpilih,
              decoration: const InputDecoration(
                labelText: 'Mata Kuliah',
                prefixIcon: Icon(Icons.school_outlined),
                border: OutlineInputBorder(),
              ),
              items: opsiMatkul
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _matkulTerpilih = val);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _deskripsiController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan / Deskripsi Tugas (Opsional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.grey.shade400),
              ),
              child: ListTile(
                leading: const Icon(Icons.event_available, color: Colors.indigo),
                title: const Text('Tenggat Waktu (Deadline)'),
                subtitle: Text(
                  DateFormat('EEEE, dd MMM yyyy • HH:mm')
                      .format(_deadlineTerpilih),
                ),
                trailing: TextButton(
                  onPressed: _pilihWaktuDeadline,
                  child: const Text('Ubah'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text('Aktifkan Notifikasi Pengingat'),
              subtitle: const Text('Notifikasi muncul 1 jam sebelum tenggat'),
              value: _pengingatAktif,
              onChanged: (val) => setState(() => _pengingatAktif = val),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _simpan,
                icon: const Icon(Icons.save),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Tugas'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}