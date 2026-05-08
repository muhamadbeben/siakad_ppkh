import 'package:cloud_firestore/cloud_firestore.dart';

class SantriModel {
  final String id;
  final String nis; // Nomor Induk Santri
  final String nama;
  final String jenisKelamin;
  final String tempatLahir;
  final DateTime tanggalLahir;
  final String alamat;
  final String namaWali;
  final String noTeleponWali;
  final String kelas;
  final String angkatan;
  final String statusKelulusan; // aktif, lulus, tidak_lulus, keluar
  final String fotoUrl;
  final String userId; // Linked Firebase Auth UID
  final String waliUserId; // Wali santri Firebase Auth UID
  final DateTime createdAt;
  final DateTime updatedAt;

  SantriModel({
    required this.id,
    required this.nis,
    required this.nama,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.alamat,
    required this.namaWali,
    required this.noTeleponWali,
    required this.kelas,
    required this.angkatan,
    this.statusKelulusan = 'aktif',
    this.fotoUrl = '',
    this.userId = '',
    this.waliUserId = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory SantriModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SantriModel(
      id: doc.id,
      nis: data['nis'] ?? '',
      nama: data['nama'] ?? '',
      jenisKelamin: data['jenis_kelamin'] ?? 'L',
      tempatLahir: data['tempat_lahir'] ?? '',
      tanggalLahir: (data['tanggal_lahir'] as Timestamp?)?.toDate() ?? DateTime.now(),
      alamat: data['alamat'] ?? '',
      namaWali: data['nama_wali'] ?? '',
      noTeleponWali: data['no_telepon_wali'] ?? '',
      kelas: data['kelas'] ?? '',
      angkatan: data['angkatan'] ?? '',
      statusKelulusan: data['status_kelulusan'] ?? 'aktif',
      fotoUrl: data['foto_url'] ?? '',
      userId: data['user_id'] ?? '',
      waliUserId: data['wali_user_id'] ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nis': nis,
      'nama': nama,
      'jenis_kelamin': jenisKelamin,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': Timestamp.fromDate(tanggalLahir),
      'alamat': alamat,
      'nama_wali': namaWali,
      'no_telepon_wali': noTeleponWali,
      'kelas': kelas,
      'angkatan': angkatan,
      'status_kelulusan': statusKelulusan,
      'foto_url': fotoUrl,
      'user_id': userId,
      'wali_user_id': waliUserId,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  SantriModel copyWith({
    String? id, String? nis, String? nama, String? jenisKelamin,
    String? tempatLahir, DateTime? tanggalLahir, String? alamat,
    String? namaWali, String? noTeleponWali, String? kelas,
    String? angkatan, String? statusKelulusan, String? fotoUrl,
    String? userId, String? waliUserId, DateTime? updatedAt,
  }) {
    return SantriModel(
      id: id ?? this.id,
      nis: nis ?? this.nis,
      nama: nama ?? this.nama,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      tempatLahir: tempatLahir ?? this.tempatLahir,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      alamat: alamat ?? this.alamat,
      namaWali: namaWali ?? this.namaWali,
      noTeleponWali: noTeleponWali ?? this.noTeleponWali,
      kelas: kelas ?? this.kelas,
      angkatan: angkatan ?? this.angkatan,
      statusKelulusan: statusKelulusan ?? this.statusKelulusan,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      userId: userId ?? this.userId,
      waliUserId: waliUserId ?? this.waliUserId,
      createdAt: this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get usia {
    final now = DateTime.now();
    int age = now.year - tanggalLahir.year;
    if (now.month < tanggalLahir.month ||
        (now.month == tanggalLahir.month && now.day < tanggalLahir.day)) {
      age--;
    }
    return '$age tahun';
  }

  static const List<String> kelasList = ['1A', '1B', '2A', '2B', '3A', '3B'];
}
