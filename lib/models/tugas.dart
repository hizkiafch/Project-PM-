class Tugas {
  final int id;
  final String judul;
  final String deskripsi;
  final String mataKuliah;
  final DateTime deadline;
  bool isSelesai;
  bool pengingatAktif;

  Tugas({
    required this.id,
    required this.judul,
    this.deskripsi = '',
    required this.mataKuliah,
    required this.deadline,
    this.isSelesai = false,
    this.pengingatAktif = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'deskripsi': deskripsi,
        'mataKuliah': mataKuliah,
        'deadline': deadline.toIso8601String(),
        'isSelesai': isSelesai,
        'pengingatAktif': pengingatAktif,
      };

  factory Tugas.fromJson(Map<String, dynamic> json) => Tugas(
        id: json['id'],
        judul: json['judul'],
        deskripsi: json['deskripsi'] ?? '',
        mataKuliah: json['mataKuliah'],
        deadline: DateTime.parse(json['deadline']),
        isSelesai: json['isSelesai'] ?? false,
        pengingatAktif: json['pengingatAktif'] ?? true,
      );
}