import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/jadwal_pelajaran_model.dart';

class JadwalPelajaranService {
  static final _col = FirebaseFirestore.instance.collection(FirestoreCollections.jadwalPelajaran);

  static Future<String> tambahJadwal(JadwalPelajaranModel jadwal) async {
    final ref = await _col.add(jadwal.toMap());
    return ref.id;
  }

  static Future<void> updateJadwal(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }

  static Future<void> deleteJadwal(String id) async {
    await _col.doc(id).delete();
  }

  static Stream<List<JadwalPelajaranModel>> streamJadwalByKelas({
    required String kelas,
    required String semester,
    required String tahunAjaran,
  }) {
    return _col
        .where('kelas', isEqualTo: kelas)
        .where('semester', isEqualTo: semester)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .where('is_aktif', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(JadwalPelajaranModel.fromFirestore).toList();
      // Sort by hari then jam
      list.sort((a, b) {
        final hariOrder = JadwalPelajaranModel.hariList;
        final hariComp = hariOrder.indexOf(a.hari).compareTo(hariOrder.indexOf(b.hari));
        if (hariComp != 0) return hariComp;
        return a.jamMulai.compareTo(b.jamMulai);
      });
      return list;
    });
  }

  static Stream<List<JadwalPelajaranModel>> streamJadwalByGuru(String guruId) {
    return _col
        .where('guru_id', isEqualTo: guruId)
        .where('is_aktif', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map(JadwalPelajaranModel.fromFirestore).toList());
  }

  // Cek konflik jadwal (kelas, hari, jam yang sama)
  static Future<bool> cekKonflik({
    required String kelas,
    required String hari,
    required String jamMulai,
    required String jamSelesai,
    required String tahunAjaran,
    required String semester,
    String? excludeId,
  }) async {
    final snap = await _col
        .where('kelas', isEqualTo: kelas)
        .where('hari', isEqualTo: hari)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .where('semester', isEqualTo: semester)
        .where('is_aktif', isEqualTo: true)
        .get();

    for (final doc in snap.docs) {
      if (excludeId != null && doc.id == excludeId) continue;
      final j = JadwalPelajaranModel.fromFirestore(doc);
      // Cek overlap
      if (jamMulai.compareTo(j.jamSelesai) < 0 && jamSelesai.compareTo(j.jamMulai) > 0) {
        return true;
      }
    }
    return false;
  }

  // Get jadwal hari ini untuk santri
  static Future<List<JadwalPelajaranModel>> getJadwalHariIni({
    required String kelas,
    required String semester,
    required String tahunAjaran,
  }) async {
    final hariIni = _getHariIndonesia(DateTime.now().weekday);
    final snap = await _col
        .where('kelas', isEqualTo: kelas)
        .where('hari', isEqualTo: hariIni)
        .where('semester', isEqualTo: semester)
        .where('tahun_ajaran', isEqualTo: tahunAjaran)
        .where('is_aktif', isEqualTo: true)
        .get();

    final list = snap.docs.map(JadwalPelajaranModel.fromFirestore).toList();
    list.sort((a, b) => a.jamMulai.compareTo(b.jamMulai));
    return list;
  }

  static String _getHariIndonesia(int weekday) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return days[weekday - 1];
  }
}
