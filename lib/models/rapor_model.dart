import 'package:cloud_firestore/cloud_firestore.dart';

class RaporModel {
  final String id;
  final String santriId;
  final String santriNama;
  final String nis;
  final String kelas;
  final String semester;
  final String tahunAjaran;
  final Map<String, double> nilaiPerMapel; // mapel -> nilai akhir
  final double rataRata;
  final int peringkat;
  final String catatan;
  final String statusKenaikan; // naik, tidak_naik, lulus, tidak_lulus
  final int jumlahHadir;
  final int jumlahIzin;
  final int jumlahSakit;
  final int jumlahAlfa;
  final String guruWaliKelas;
  final DateTime diterbitkan;
  final DateTime createdAt;

  RaporModel({
    required this.id,
    required this.santriId,
    required this.santriNama,
    required this.nis,
    required this.kelas,
    required this.semester,
    required this.tahunAjaran,
    required this.nilaiPerMapel,
    required this.peringkat,
    this.catatan = '',
    required this.statusKenaikan,
    required this.jumlahHadir,
    required this.jumlahIzin,
    required this.jumlahSakit,
    required this.jumlahAlfa,
    required this.guruWaliKelas,
    required this.diterbitkan,
    required this.createdAt,
  }) : rataRata = nilaiPerMapel.isEmpty
            ? 0
            : nilaiPerMapel.values.reduce((a, b) => a + b) / nilaiPerMapel.length;

  factory RaporModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RaporModel(
      id: doc.id,
      santriId: data['santri_id'] ?? '',
      santriNama: data['santri_nama'] ?? '',
      nis: data['nis'] ?? '',
      kelas: data['kelas'] ?? '',
      semester: data['semester'] ?? '1',
      tahunAjaran: data['tahun_ajaran'] ?? '',
      nilaiPerMapel: Map<String, double>.from(
        (data['nilai_per_mapel'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      ),
      peringkat: data['peringkat'] ?? 0,
      catatan: data['catatan'] ?? '',
      statusKenaikan: data['status_kenaikan'] ?? 'naik',
      jumlahHadir: data['jumlah_hadir'] ?? 0,
      jumlahIzin: data['jumlah_izin'] ?? 0,
      jumlahSakit: data['jumlah_sakit'] ?? 0,
      jumlahAlfa: data['jumlah_alfa'] ?? 0,
      guruWaliKelas: data['guru_wali_kelas'] ?? '',
      diterbitkan: (data['diterbitkan'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'santri_id': santriId,
      'santri_nama': santriNama,
      'nis': nis,
      'kelas': kelas,
      'semester': semester,
      'tahun_ajaran': tahunAjaran,
      'nilai_per_mapel': nilaiPerMapel,
      'rata_rata': rataRata,
      'peringkat': peringkat,
      'catatan': catatan,
      'status_kenaikan': statusKenaikan,
      'jumlah_hadir': jumlahHadir,
      'jumlah_izin': jumlahIzin,
      'jumlah_sakit': jumlahSakit,
      'jumlah_alfa': jumlahAlfa,
      'guru_wali_kelas': guruWaliKelas,
      'diterbitkan': Timestamp.fromDate(diterbitkan),
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  int get totalHariEfektif => jumlahHadir + jumlahIzin + jumlahSakit + jumlahAlfa;
  double get persentaseKehadiran =>
      totalHariEfektif == 0 ? 0 : (jumlahHadir / totalHariEfektif) * 100;
}
