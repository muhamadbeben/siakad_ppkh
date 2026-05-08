import 'package:cloud_firestore/cloud_firestore.dart';

class NilaiModel {
  final String id;
  final String santriId;
  final String santriNama;
  final String mataPelajaran;
  final String kelas;
  final String semester;
  final String tahunAjaran;
  final double nilaiHarian;
  final double nilaiUTS;
  final double nilaiUAS;
  final double nilaiAkhir; // Dihitung otomatis
  final String kategoriNilai; // A, B, C, D, E
  final String guruId;
  final String guruNama;
  final DateTime createdAt;
  final DateTime updatedAt;

  NilaiModel({
    required this.id,
    required this.santriId,
    required this.santriNama,
    required this.mataPelajaran,
    required this.kelas,
    required this.semester,
    required this.tahunAjaran,
    required this.nilaiHarian,
    required this.nilaiUTS,
    required this.nilaiUAS,
    required this.guruId,
    required this.guruNama,
    required this.createdAt,
    required this.updatedAt,
  })  : nilaiAkhir = _hitungNilaiAkhir(nilaiHarian, nilaiUTS, nilaiUAS),
        kategoriNilai = _hitungKategori(_hitungNilaiAkhir(nilaiHarian, nilaiUTS, nilaiUAS));

  static double _hitungNilaiAkhir(double harian, double uts, double uas) {
    return (harian * 0.4) + (uts * 0.3) + (uas * 0.3);
  }

  static String _hitungKategori(double nilai) {
    if (nilai >= 90) return 'A';
    if (nilai >= 80) return 'B';
    if (nilai >= 70) return 'C';
    if (nilai >= 60) return 'D';
    return 'E';
  }

  factory NilaiModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NilaiModel(
      id: doc.id,
      santriId: data['santri_id'] ?? '',
      santriNama: data['santri_nama'] ?? '',
      mataPelajaran: data['mata_pelajaran'] ?? '',
      kelas: data['kelas'] ?? '',
      semester: data['semester'] ?? '1',
      tahunAjaran: data['tahun_ajaran'] ?? '',
      nilaiHarian: (data['nilai_harian'] ?? 0).toDouble(),
      nilaiUTS: (data['nilai_uts'] ?? 0).toDouble(),
      nilaiUAS: (data['nilai_uas'] ?? 0).toDouble(),
      guruId: data['guru_id'] ?? '',
      guruNama: data['guru_nama'] ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'santri_id': santriId,
      'santri_nama': santriNama,
      'mata_pelajaran': mataPelajaran,
      'kelas': kelas,
      'semester': semester,
      'tahun_ajaran': tahunAjaran,
      'nilai_harian': nilaiHarian,
      'nilai_uts': nilaiUTS,
      'nilai_uas': nilaiUAS,
      'nilai_akhir': nilaiAkhir,
      'kategori_nilai': kategoriNilai,
      'guru_id': guruId,
      'guru_nama': guruNama,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  static const List<String> mataPelajaranList = [
    'Al-Quran & Tahfidz',
    'Fiqih',
    'Aqidah Akhlak',
    'Bahasa Arab',
    'Tarikh Islam',
    'Tafsir',
    'Hadits',
    'Nahwu Shorof',
    'Matematika',
    'Bahasa Indonesia',
    'Bahasa Inggris',
    'IPA',
  ];

  static const List<String> semesterList = ['1', '2'];
}
