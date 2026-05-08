import 'package:cloud_firestore/cloud_firestore.dart';

class JadwalPelajaranModel {
  final String id;
  final String mataPelajaran;
  final String kelas;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String guruId;
  final String guruNama;
  final String ruangan;
  final String tahunAjaran;
  final String semester;
  final bool isAktif;
  final DateTime createdAt;

  JadwalPelajaranModel({
    required this.id,
    required this.mataPelajaran,
    required this.kelas,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.guruId,
    required this.guruNama,
    required this.ruangan,
    required this.tahunAjaran,
    required this.semester,
    this.isAktif = true,
    required this.createdAt,
  });

  factory JadwalPelajaranModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JadwalPelajaranModel(
      id: doc.id,
      mataPelajaran: data['mata_pelajaran'] ?? '',
      kelas: data['kelas'] ?? '',
      hari: data['hari'] ?? '',
      jamMulai: data['jam_mulai'] ?? '',
      jamSelesai: data['jam_selesai'] ?? '',
      guruId: data['guru_id'] ?? '',
      guruNama: data['guru_nama'] ?? '',
      ruangan: data['ruangan'] ?? '',
      tahunAjaran: data['tahun_ajaran'] ?? '',
      semester: data['semester'] ?? '1',
      isAktif: data['is_aktif'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'mata_pelajaran': mataPelajaran,
      'kelas': kelas,
      'hari': hari,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'guru_id': guruId,
      'guru_nama': guruNama,
      'ruangan': ruangan,
      'tahun_ajaran': tahunAjaran,
      'semester': semester,
      'is_aktif': isAktif,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  static const List<String> hariList = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'
  ];

  static const List<String> jamList = [
    '07:00', '07:30', '08:00', '08:30', '09:00', '09:30',
    '10:00', '10:30', '11:00', '11:30', '12:00', '13:00',
    '13:30', '14:00', '14:30', '15:00', '15:30', '16:00',
  ];

  String get durasiMenit {
    final mulai = jamMulai.split(':');
    final selesai = jamSelesai.split(':');
    final totalMulai = int.parse(mulai[0]) * 60 + int.parse(mulai[1]);
    final totalSelesai = int.parse(selesai[0]) * 60 + int.parse(selesai[1]);
    return '${totalSelesai - totalMulai} menit';
  }
}
