import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/rapor_model.dart';
import '../models/nilai_model.dart';
import '../models/santri_model.dart';

class RaporService {
  static final _col = FirebaseFirestore.instance.collection(FirestoreCollections.rapor);

  // CREATE
  static Future<String> tambahRapor(RaporModel rapor) async {
    final ref = await _col.add(rapor.toMap());
    return ref.id;
  }

  // UPDATE
  static Future<void> updateRapor(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }

  // DELETE
  static Future<void> deleteRapor(String id) async {
    await _col.doc(id).delete();
  }

  // READ - Rapor by santri
  static Stream<List<RaporModel>> streamRaporBySantri(String santriId) {
    return _col
        .where('santri_id', isEqualTo: santriId)
        .orderBy('diterbitkan', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(RaporModel.fromFirestore).toList());
  }

  // READ - Rapor terbaru by santri
  static Future<RaporModel?> getRaporTerbaru(String santriId) async {
    final snap = await _col
        .where('santri_id', isEqualTo: santriId)
        .orderBy('diterbitkan', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return RaporModel.fromFirestore(snap.docs.first);
  }

  // READ - Semua rapor by kelas
  static Stream<List<RaporModel>> streamRaporByKelas({
    required String kelas,
    required String semester,
    required String tahunAjaran,
  }) {
    return _col
        .where('kelas', isEqualTo: kelas)
        .where('semester', isEqualTo: semester)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .snapshots()
        .map((snap) => snap.docs.map(RaporModel.fromFirestore).toList());
  }

  // Generate rapor dari data nilai
  static Future<RaporModel> generateRapor({
    required SantriModel santri,
    required List<NilaiModel> nilaiList,
    required String semester,
    required String tahunAjaran,
    required String guruWaliKelas,
    required int jumlahHadir,
    required int jumlahIzin,
    required int jumlahSakit,
    required int jumlahAlfa,
    required String catatan,
    required int peringkat,
  }) async {
    // Kumpulkan nilai per mapel
    final Map<String, double> nilaiPerMapel = {};
    for (final nilai in nilaiList.where((n) => n.santriId == santri.id)) {
      nilaiPerMapel[nilai.mataPelajaran] = nilai.nilaiAkhir;
    }

    final rataRata = nilaiPerMapel.isEmpty
        ? 0.0
        : nilaiPerMapel.values.reduce((a, b) => a + b) / nilaiPerMapel.length;

    // Tentukan status kenaikan
    String statusKenaikan;
    final totalHari = jumlahHadir + jumlahIzin + jumlahSakit + jumlahAlfa;
    final persenKehadiran = totalHari == 0 ? 0.0 : (jumlahHadir / totalHari) * 100;

    if (rataRata >= 70 && persenKehadiran >= 75) {
      statusKenaikan = semester == '2' ? 'lulus' : 'naik';
    } else {
      statusKenaikan = semester == '2' ? 'tidak_lulus' : 'tidak_naik';
    }

    return RaporModel(
      id: '',
      santriId: santri.id,
      santriNama: santri.nama,
      nis: santri.nis,
      kelas: santri.kelas,
      semester: semester,
      tahunAjaran: tahunAjaran,
      nilaiPerMapel: nilaiPerMapel,
      peringkat: peringkat,
      catatan: catatan,
      statusKenaikan: statusKenaikan,
      jumlahHadir: jumlahHadir,
      jumlahIzin: jumlahIzin,
      jumlahSakit: jumlahSakit,
      jumlahAlfa: jumlahAlfa,
      guruWaliKelas: guruWaliKelas,
      diterbitkan: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }
}
