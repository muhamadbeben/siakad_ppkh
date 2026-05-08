import 'package:cloud_firestore/cloud_firestore.dart';

class PrediksiModel {
  final String id;
  final String santriId;
  final String santriNama;
  final String kelas;
  final String tahunAjaran;
  // Fitur input untuk Decision Tree
  final double rataRataNilai;
  final double tingkatKehadiran; // persentase 0-100
  final double nilaiAkhlak; // 0-100
  final double nilaiTahfidz; // 0-100
  final int jumlahPelanggaranDisiplin;
  final double progressTahfidz; // persentase hafalan
  // Output Decision Tree
  final String hasilPrediksi; // LULUS / TIDAK_LULUS
  final double probabilitasLulus; // 0.0 - 1.0
  final String tingkatKepercayaan; // Tinggi, Sedang, Rendah
  final Map<String, double> nilaiFeature; // detail bobot setiap fitur
  final List<String> rekomendasiPeningkatan;
  final String pathKeputusan; // jalur decision tree yang dilalui
  final DateTime tanggalPrediksi;
  final String dibuatOleh;

  PrediksiModel({
    required this.id,
    required this.santriId,
    required this.santriNama,
    required this.kelas,
    required this.tahunAjaran,
    required this.rataRataNilai,
    required this.tingkatKehadiran,
    required this.nilaiAkhlak,
    required this.nilaiTahfidz,
    required this.jumlahPelanggaranDisiplin,
    required this.progressTahfidz,
    required this.hasilPrediksi,
    required this.probabilitasLulus,
    required this.tingkatKepercayaan,
    required this.nilaiFeature,
    required this.rekomendasiPeningkatan,
    required this.pathKeputusan,
    required this.tanggalPrediksi,
    required this.dibuatOleh,
  });

  bool get isLulus => hasilPrediksi == 'LULUS';

  factory PrediksiModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PrediksiModel(
      id: doc.id,
      santriId: data['santri_id'] ?? '',
      santriNama: data['santri_nama'] ?? '',
      kelas: data['kelas'] ?? '',
      tahunAjaran: data['tahun_ajaran'] ?? '',
      rataRataNilai: (data['rata_rata_nilai'] ?? 0).toDouble(),
      tingkatKehadiran: (data['tingkat_kehadiran'] ?? 0).toDouble(),
      nilaiAkhlak: (data['nilai_akhlak'] ?? 0).toDouble(),
      nilaiTahfidz: (data['nilai_tahfidz'] ?? 0).toDouble(),
      jumlahPelanggaranDisiplin: data['jumlah_pelanggaran_disiplin'] ?? 0,
      progressTahfidz: (data['progress_tahfidz'] ?? 0).toDouble(),
      hasilPrediksi: data['hasil_prediksi'] ?? 'TIDAK_LULUS',
      probabilitasLulus: (data['probabilitas_lulus'] ?? 0).toDouble(),
      tingkatKepercayaan: data['tingkat_kepercayaan'] ?? 'Rendah',
      nilaiFeature: Map<String, double>.from(
        (data['nilai_feature'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      ),
      rekomendasiPeningkatan: List<String>.from(data['rekomendasi_peningkatan'] ?? []),
      pathKeputusan: data['path_keputusan'] ?? '',
      tanggalPrediksi: (data['tanggal_prediksi'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dibuatOleh: data['dibuat_oleh'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'santri_id': santriId,
      'santri_nama': santriNama,
      'kelas': kelas,
      'tahun_ajaran': tahunAjaran,
      'rata_rata_nilai': rataRataNilai,
      'tingkat_kehadiran': tingkatKehadiran,
      'nilai_akhlak': nilaiAkhlak,
      'nilai_tahfidz': nilaiTahfidz,
      'jumlah_pelanggaran_disiplin': jumlahPelanggaranDisiplin,
      'progress_tahfidz': progressTahfidz,
      'hasil_prediksi': hasilPrediksi,
      'probabilitas_lulus': probabilitasLulus,
      'tingkat_kepercayaan': tingkatKepercayaan,
      'nilai_feature': nilaiFeature,
      'rekomendasi_peningkatan': rekomendasiPeningkatan,
      'path_keputusan': pathKeputusan,
      'tanggal_prediksi': Timestamp.fromDate(tanggalPrediksi),
      'dibuat_oleh': dibuatOleh,
    };
  }
}
