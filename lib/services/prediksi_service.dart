import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/prediksi_model.dart';
import '../models/santri_model.dart';
import '../services/decision_tree_service.dart';
import '../services/nilai_service.dart';

class PrediksiService {
  static final _col = FirebaseFirestore.instance.collection(FirestoreCollections.prediksi);

  // Jalankan prediksi decision tree
  static Future<PrediksiModel> jalankanPrediksi({
    required SantriModel santri,
    required double tingkatKehadiran,
    required double nilaiAkhlak,
    required double nilaiTahfidz,
    required int jumlahPelanggaran,
    required double progressTahfidz,
    required String tahunAjaran,
    required String dibuatOleh,
  }) async {
    // Ambil rata-rata nilai dari Firestore
    final rataRataNilai = await NilaiService.getRataRataNilai(santri.id, tahunAjaran);

    // Jalankan algoritma Decision Tree
    final result = DecisionTreeService.prediksi(
      rataRataNilai: rataRataNilai,
      tingkatKehadiran: tingkatKehadiran,
      nilaiAkhlak: nilaiAkhlak,
      nilaiTahfidz: nilaiTahfidz,
      jumlahPelanggaran: jumlahPelanggaran,
      progressTahfidz: progressTahfidz,
    );

    final prediksi = PrediksiModel(
      id: '',
      santriId: santri.id,
      santriNama: santri.nama,
      kelas: santri.kelas,
      tahunAjaran: tahunAjaran,
      rataRataNilai: rataRataNilai,
      tingkatKehadiran: tingkatKehadiran,
      nilaiAkhlak: nilaiAkhlak,
      nilaiTahfidz: nilaiTahfidz,
      jumlahPelanggaranDisiplin: jumlahPelanggaran,
      progressTahfidz: progressTahfidz,
      hasilPrediksi: result.hasilPrediksi,
      probabilitasLulus: result.probabilitasLulus,
      tingkatKepercayaan: result.tingkatKepercayaan,
      nilaiFeature: result.nilaiFeature,
      rekomendasiPeningkatan: result.rekomendasiPeningkatan,
      pathKeputusan: result.pathKeputusan,
      tanggalPrediksi: DateTime.now(),
      dibuatOleh: dibuatOleh,
    );

    // Simpan ke Firestore
    final ref = await _col.add(prediksi.toMap());

    // Update status kelulusan santri
    await FirebaseFirestore.instance
        .collection(FirestoreCollections.santri)
        .doc(santri.id)
        .update({
      'status_kelulusan': result.hasilPrediksi == 'LULUS' ? 'lulus' : 'tidak_lulus',
      'updated_at': FieldValue.serverTimestamp(),
    });

    return PrediksiModel(
      id: ref.id,
      santriId: prediksi.santriId,
      santriNama: prediksi.santriNama,
      kelas: prediksi.kelas,
      tahunAjaran: prediksi.tahunAjaran,
      rataRataNilai: prediksi.rataRataNilai,
      tingkatKehadiran: prediksi.tingkatKehadiran,
      nilaiAkhlak: prediksi.nilaiAkhlak,
      nilaiTahfidz: prediksi.nilaiTahfidz,
      jumlahPelanggaranDisiplin: prediksi.jumlahPelanggaranDisiplin,
      progressTahfidz: prediksi.progressTahfidz,
      hasilPrediksi: prediksi.hasilPrediksi,
      probabilitasLulus: prediksi.probabilitasLulus,
      tingkatKepercayaan: prediksi.tingkatKepercayaan,
      nilaiFeature: prediksi.nilaiFeature,
      rekomendasiPeningkatan: prediksi.rekomendasiPeningkatan,
      pathKeputusan: prediksi.pathKeputusan,
      tanggalPrediksi: prediksi.tanggalPrediksi,
      dibuatOleh: prediksi.dibuatOleh,
    );
  }

  // READ - Stream prediksi terbaru semua santri
  static Stream<List<PrediksiModel>> streamSemuaPrediksi() {
    return _col
        .orderBy('tanggal_prediksi', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PrediksiModel.fromFirestore).toList());
  }

  // READ - Prediksi by santri
  static Stream<List<PrediksiModel>> streamPrediksiById(String santriId) {
    return _col
        .where('santri_id', isEqualTo: santriId)
        .orderBy('tanggal_prediksi', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PrediksiModel.fromFirestore).toList());
  }

  // READ - Prediksi terbaru by santri
  static Future<PrediksiModel?> getPrediksiTerbaru(String santriId) async {
    final snap = await _col
        .where('santri_id', isEqualTo: santriId)
        .orderBy('tanggal_prediksi', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return PrediksiModel.fromFirestore(snap.docs.first);
  }

  // READ - Statistik prediksi
  static Future<Map<String, dynamic>> getStatistikPrediksi(String tahunAjaran) async {
    final snap = await _col
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .get();

    final list = snap.docs.map(PrediksiModel.fromFirestore).toList();
    final lulus = list.where((p) => p.isLulus).length;
    final tidakLulus = list.length - lulus;

    return {
      'total': list.length,
      'lulus': lulus,
      'tidak_lulus': tidakLulus,
      'persentase_lulus': list.isEmpty ? 0.0 : (lulus / list.length) * 100,
      'rata_probabilitas': list.isEmpty
          ? 0.0
          : list.fold(0.0, (s, p) => s + p.probabilitasLulus) / list.length,
    };
  }

  static Future<void> deletePrediksi(String id) async {
    await _col.doc(id).delete();
  }
}
