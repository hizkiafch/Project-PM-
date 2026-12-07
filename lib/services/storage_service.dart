import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mata_kuliah.dart';
import '../models/tugas.dart';
import 'notification_helper.dart';

class StorageService extends ChangeNotifier {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final NotificationHelper _notifHelper = NotificationHelper();

  List<MataKuliah> _daftarMatkul = [];
  List<Tugas> _daftarTugas = [];

  List<MataKuliah> get daftarMatkul => _daftarMatkul;
  List<Tugas> get daftarTugas => _daftarTugas;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final sudahInisialisasi = prefs.getBool('tugasku_initialized') ?? false;

    if (!sudahInisialisasi) {
      // Data awal saat aplikasi pertama kali dipasang
      _daftarMatkul = [
        MataKuliah(
          id: '1',
          nama: 'Pemrograman Mobile',
          hari: 'Senin',
          jam: '08:00 - 10:30',
          ruangan: 'Lab Komputer 2',
          dosen: 'Dr. Budi Santoso',
          warnaIndex: 0,
        ),
        MataKuliah(
          id: '2',
          nama: 'Basis Data Lanjut',
          hari: 'Senin',
          jam: '13:00 - 15:00',
          ruangan: 'Ruang B-304',
          dosen: 'Siti Aminah, M.Kom',
          warnaIndex: 1,
        ),
        MataKuliah(
          id: '3',
          nama: 'Rekayasa Perangkat Lunak',
          hari: 'Selasa',
          jam: '09:30 - 12:00',
          ruangan: 'Ruang A-201',
          dosen: 'Ahmad Fauzi, M.T',
          warnaIndex: 2,
        ),
      ];

      _daftarTugas = [
        Tugas(
          id: 101,
          judul: 'Implementasi CRUD & Navigasi Flutter',
          deskripsi:
              'Membuat fitur tambah, edit, hapus jadwal kuliah dan tugas dengan navigasi antar layar.',
          mataKuliah: 'Pemrograman Mobile',
          deadline: DateTime.now().add(const Duration(hours: 6)),
          isSelesai: false,
          pengingatAktif: true,
        ),
        Tugas(
          id: 102,
          judul: 'Desain ERD Sistem Akademik',
          deskripsi: 'Kumpulkan dalam format PDF maksimal pukul 23.59.',
          mataKuliah: 'Basis Data Lanjut',
          deadline: DateTime.now().add(const Duration(days: 2)),
          isSelesai: false,
          pengingatAktif: true,
        ),
      ];

      await prefs.setBool('tugasku_initialized', true);
      await _simpanKePrefs();
    } else {
      final matkulJson = prefs.getString('data_matkul');
      final tugasJson = prefs.getString('data_tugas');

      if (matkulJson != null) {
        final List decoded = jsonDecode(matkulJson);
        _daftarMatkul = decoded.map((e) => MataKuliah.fromJson(e)).toList();
      }
      if (tugasJson != null) {
        final List decoded = jsonDecode(tugasJson);
        _daftarTugas = decoded.map((e) => Tugas.fromJson(e)).toList();
      }
    }
    notifyListeners();
  }

  Future<void> _simpanKePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'data_matkul',
      jsonEncode(_daftarMatkul.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'data_tugas',
      jsonEncode(_daftarTugas.map((e) => e.toJson()).toList()),
    );
  }

  // ==================== CRUD MATA KULIAH ====================
  Future<void> tambahMatkul(MataKuliah matkul) async {
    _daftarMatkul.add(matkul);
    await _simpanKePrefs();
    notifyListeners();
  }

  Future<void> updateMatkul(MataKuliah matkulBaru) async {
    final index = _daftarMatkul.indexWhere((m) => m.id == matkulBaru.id);
    if (index != -1) {
      _daftarMatkul[index] = matkulBaru;
      await _simpanKePrefs();
      notifyListeners();
    }
  }

  Future<void> hapusMatkul(String id) async {
    _daftarMatkul.removeWhere((m) => m.id == id);
    await _simpanKePrefs();
    notifyListeners();
  }

  // ==================== CRUD TUGAS ====================
  Future<void> tambahTugas(Tugas tugas) async {
    _daftarTugas.insert(0, tugas);
    if (tugas.pengingatAktif && !tugas.isSelesai) {
      await _notifHelper.jadwalkanPengingatTugas(tugas);
    }
    await _simpanKePrefs();
    notifyListeners();
  }

  Future<void> updateTugas(Tugas tugasBaru) async {
    final index = _daftarTugas.indexWhere((t) => t.id == tugasBaru.id);
    if (index != -1) {
      _daftarTugas[index] = tugasBaru;
      await _notifHelper.batalkanPengingat(tugasBaru.id);
      if (tugasBaru.pengingatAktif && !tugasBaru.isSelesai) {
        await _notifHelper.jadwalkanPengingatTugas(tugasBaru);
      }
      await _simpanKePrefs();
      notifyListeners();
    }
  }

  Future<void> toggleSelesaiTugas(int id, bool selesai) async {
    final index = _daftarTugas.indexWhere((t) => t.id == id);
    if (index != -1) {
      _daftarTugas[index].isSelesai = selesai;
      if (selesai) {
        _daftarTugas[index].pengingatAktif = false;
        await _notifHelper.batalkanPengingat(id);
      }
      await _simpanKePrefs();
      notifyListeners();
    }
  }

  Future<void> togglePengingatTugas(int id) async {
    final index = _daftarTugas.indexWhere((t) => t.id == id);
    if (index != -1 && !_daftarTugas[index].isSelesai) {
      final tugas = _daftarTugas[index];
      tugas.pengingatAktif = !tugas.pengingatAktif;
      if (tugas.pengingatAktif) {
        await _notifHelper.jadwalkanPengingatTugas(tugas);
      } else {
        await _notifHelper.batalkanPengingat(tugas.id);
      }
      await _simpanKePrefs();
      notifyListeners();
    }
  }

  Future<void> hapusTugas(int id) async {
    await _notifHelper.batalkanPengingat(id);
    _daftarTugas.removeWhere((t) => t.id == id);
    await _simpanKePrefs();
    notifyListeners();
  }
}