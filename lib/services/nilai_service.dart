import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/nilai_model.dart';

class NilaiService {
  static final _col = FirebaseFirestore.instance.collection(FirestoreCollections.nilai);

  // CREATE
  static Future<String> tambahNilai(NilaiModel nilai) async {
    final ref = await _col.add(nilai.toMap());
    return ref.id;
  }

  // UPDATE
  static Future<void> updateNilai(String id, Map<String, dynamic> data) async {
    data['updated_at'] = FieldValue.serverTimestamp();
    // Hitung ulang nilai akhir
    if (data.containsKey('nilai_harian') || data.containsKey('nilai_uts') || data.containsKey('nilai_uas')) {
      final doc = await _col.doc(id).get();
      final existing = doc.data() as Map<String, dynamic>;
      final harian = (data['nilai_harian'] ?? existing['nilai_harian'] ?? 0).toDouble();
      final uts = (data['nilai_uts'] ?? existing['nilai_uts'] ?? 0).toDouble();
      final uas = (data['nilai_uas'] ?? existing['nilai_uas'] ?? 0).toDouble();
      final akhir = (harian * 0.4) + (uts * 0.3) + (uas * 0.3);
      data['nilai_akhir'] = akhir;
      data['kategori_nilai'] = _hitungKategori(akhir);
    }
    await _col.doc(id).update(data);
  }

  // DELETE
  static Future<void> deleteNilai(String id) async {
    await _col.doc(id).delete();
  }

  // READ - Stream nilai by santri
  static Stream<List<NilaiModel>> streamNilaiBySantri(String santriId) {
    return _col
        .where('santri_id', isEqualTo: santriId)
        .orderBy('mata_pelajaran')
        .snapshots()
        .map((snap) => snap.docs.map(NilaiModel.fromFirestore).toList());
  }

  // READ - Nilai by santri, semester, tahun
  static Future<List<NilaiModel>> getNilaiBySantriSemester({
    required String santriId,
    required String semester,
    required String tahunAjaran,
  }) async {
    final snap = await _col
        .where('santri_id', isEqualTo: santriId)
        .where('semester', isEqualTo: semester)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .get();
    return snap.docs.map(NilaiModel.fromFirestore).toList();
  }

  // READ - Semua nilai by kelas
  static Stream<List<NilaiModel>> streamNilaiByKelas({
    required String kelas,
    required String semester,
    required String tahunAjaran,
  }) {
    return _col
        .where('kelas', isEqualTo: kelas)
        .where('semester', isEqualTo: semester)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .snapshots()
        .map((snap) => snap.docs.map(NilaiModel.fromFirestore).toList());
  }

  // READ - Nilai by guru
  static Stream<List<NilaiModel>> streamNilaiByGuru(String guruId) {
    return _col
        .where('guru_id', isEqualTo: guruId)
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(NilaiModel.fromFirestore).toList());
  }

  // Hitung rata-rata nilai santri
  static Future<double> getRataRataNilai(String santriId, String tahunAjaran) async {
    final snap = await _col
        .where('santri_id', isEqualTo: santriId)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .get();

    if (snap.docs.isEmpty) return 0.0;
    final nilaiList = snap.docs.map(NilaiModel.fromFirestore).toList();
    final total = nilaiList.fold(0.0, (sum, n) => sum + n.nilaiAkhir);
    return total / nilaiList.length;
  }

  // Rekap nilai per mapel dalam satu kelas
  static Future<Map<String, double>> getRekap({
    required String kelas,
    required String tahunAjaran,
    required String semester,
  }) async {
    final snap = await _col
        .where('kelas', isEqualTo: kelas)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .where('semester', isEqualTo: semester)
        .get();

    final nilaiList = snap.docs.map(NilaiModel.fromFirestore).toList();
    final Map<String, List<double>> byMapel = {};
    for (final n in nilaiList) {
      byMapel.putIfAbsent(n.mataPelajaran, () => []);
      byMapel[n.mataPelajaran]!.add(n.nilaiAkhir);
    }

    return byMapel.map((mapel, vals) =>
        MapEntry(mapel, vals.fold(0.0, (s, v) => s + v) / vals.length));
  }

  static String _hitungKategori(double nilai) {
    if (nilai >= 90) return 'A';
    if (nilai >= 80) return 'B';
    if (nilai >= 70) return 'C';
    if (nilai >= 60) return 'D';
    return 'E';
  }
}
