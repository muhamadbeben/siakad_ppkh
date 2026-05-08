import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/santri_model.dart';

class SantriService {
  static final _col = FirebaseFirestore.instance.collection(FirestoreCollections.santri);

  // CREATE
  static Future<String> tambahSantri(SantriModel santri) async {
    final ref = await _col.add(santri.toMap());
    return ref.id;
  }

  // READ - Stream semua santri
  static Stream<List<SantriModel>> streamSemuaSantri() {
    return _col.orderBy('nama').snapshots().map(
          (snap) => snap.docs.map(SantriModel.fromFirestore).toList(),
        );
  }

  // READ - Stream santri by kelas
  static Stream<List<SantriModel>> streamSantriByKelas(String kelas) {
    return _col
        .where('kelas', isEqualTo: kelas)
        .orderBy('nama')
        .snapshots()
        .map((snap) => snap.docs.map(SantriModel.fromFirestore).toList());
  }

  // READ - Stream santri by wali user id
  static Stream<List<SantriModel>> streamSantriByWali(String waliUserId) {
    return _col
        .where('wali_user_id', isEqualTo: waliUserId)
        .snapshots()
        .map((snap) => snap.docs.map(SantriModel.fromFirestore).toList());
  }

  // READ - Get single santri
  static Future<SantriModel?> getSantriById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return SantriModel.fromFirestore(doc);
  }

  // READ - Get santri by user_id
  static Future<SantriModel?> getSantriByUserId(String userId) async {
    final snap = await _col.where('user_id', isEqualTo: userId).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return SantriModel.fromFirestore(snap.docs.first);
  }

  // UPDATE
  static Future<void> updateSantri(String id, Map<String, dynamic> data) async {
    data['updated_at'] = FieldValue.serverTimestamp();
    await _col.doc(id).update(data);
  }

  // DELETE
  static Future<void> deleteSantri(String id) async {
    await _col.doc(id).delete();
  }

  // SEARCH
  static Stream<List<SantriModel>> searchSantri(String query) {
    final q = query.toLowerCase();
    return _col.orderBy('nama').snapshots().map((snap) {
      return snap.docs
          .map(SantriModel.fromFirestore)
          .where((s) =>
              s.nama.toLowerCase().contains(q) ||
              s.nis.toLowerCase().contains(q) ||
              s.kelas.toLowerCase().contains(q))
          .toList();
    });
  }

  // STATISTIK
  static Future<Map<String, int>> getStatistikSantri() async {
    final snap = await _col.get();
    final santriList = snap.docs.map(SantriModel.fromFirestore).toList();

    final Map<String, int> stats = {
      'total': santriList.length,
      'aktif': santriList.where((s) => s.statusKelulusan == 'aktif').length,
      'lulus': santriList.where((s) => s.statusKelulusan == 'lulus').length,
      'tidak_lulus': santriList.where((s) => s.statusKelulusan == 'tidak_lulus').length,
      'keluar': santriList.where((s) => s.statusKelulusan == 'keluar').length,
      'laki_laki': santriList.where((s) => s.jenisKelamin == 'L').length,
      'perempuan': santriList.where((s) => s.jenisKelamin == 'P').length,
    };

    for (final kelas in SantriModel.kelasList) {
      stats['kelas_$kelas'] = santriList.where((s) => s.kelas == kelas).length;
    }

    return stats;
  }
}
