import 'package:flutter/material.dart';

class MataKuliah {
  final String id;
  final String nama;
  final String hari;
  final String jam;
  final String ruangan;
  final String dosen;
  final int warnaIndex;

  static const List<Color> pilihanWarna = [
    Colors.indigo,
    Colors.teal,
    Colors.deepPurple,
    Color(0xFFEF6C00),
    Color(0xFF1976D2),
    Color(0xFFC2185B),
  ];

  MataKuliah({
    required this.id,
    required this.nama,
    required this.hari,
    required this.jam,
    required this.ruangan,
    required this.dosen,
    this.warnaIndex = 0,
  });

  Color get warna => pilihanWarna[warnaIndex % pilihanWarna.length];

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'hari': hari,
        'jam': jam,
        'ruangan': ruangan,
        'dosen': dosen,
        'warnaIndex': warnaIndex,
      };

  factory MataKuliah.fromJson(Map<String, dynamic> json) => MataKuliah(
        id: json['id'],
        nama: json['nama'],
        hari: json['hari'],
        jam: json['jam'],
        ruangan: json['ruangan'],
        dosen: json['dosen'],
        warnaIndex: json['warnaIndex'] ?? 0,
      );
}