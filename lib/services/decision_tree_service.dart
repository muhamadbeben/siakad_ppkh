// ============================================================
// DECISION TREE SERVICE
// Implementasi algoritma Decision Tree untuk prediksi kelulusan
// santri Pondok Pesantren Khoirul Huda
// ============================================================

class DecisionTreeService {
  // -------------------------------------------------------
  // STRUKTUR NODE DECISION TREE
  // -------------------------------------------------------
  static const _tree = {
    'feature': 'rata_rata_nilai',
    'threshold': 70.0,
    'path': 'Apakah rata-rata nilai ≥ 70?',
    'left': {
      // rata_rata_nilai < 70 → kemungkinan tidak lulus
      'feature': 'tingkat_kehadiran',
      'threshold': 75.0,
      'path': 'Apakah kehadiran ≥ 75%?',
      'left': {
        // kehadiran < 75 → tidak lulus
        'result': 'TIDAK_LULUS',
        'probability': 0.05,
        'path': 'Nilai rendah + Kehadiran rendah → Tidak Lulus',
        'reason': 'Nilai akademik dan kehadiran sangat rendah',
      },
      'right': {
        // kehadiran >= 75
        'feature': 'nilai_akhlak',
        'threshold': 70.0,
        'path': 'Apakah nilai akhlak ≥ 70?',
        'left': {
          'result': 'TIDAK_LULUS',
          'probability': 0.15,
          'path': 'Nilai rendah + Akhlak buruk → Tidak Lulus',
          'reason': 'Nilai akademik dan akhlak perlu ditingkatkan',
        },
        'right': {
          'result': 'TIDAK_LULUS',
          'probability': 0.30,
          'path': 'Nilai rendah + Akhlak baik → Tidak Lulus (Perlu Remidi)',
          'reason': 'Nilai akademik masih di bawah standar kelulusan',
        },
      },
    },
    'right': {
      // rata_rata_nilai >= 70 → lanjut ke kehadiran
      'feature': 'tingkat_kehadiran',
      'threshold': 80.0,
      'path': 'Apakah kehadiran ≥ 80%?',
      'left': {
        // kehadiran < 80
        'feature': 'jumlah_pelanggaran',
        'threshold': 5.0,
        'path': 'Apakah pelanggaran < 5?',
        'left': {
          'result': 'LULUS',
          'probability': 0.70,
          'path': 'Nilai baik + Kehadiran cukup + Pelanggaran sedikit → Lulus',
          'reason': 'Perlu meningkatkan kehadiran',
        },
        'right': {
          'result': 'TIDAK_LULUS',
          'probability': 0.25,
          'path': 'Nilai baik + Kehadiran rendah + Banyak pelanggaran → Tidak Lulus',
          'reason': 'Kehadiran rendah dan terlalu banyak pelanggaran disiplin',
        },
      },
      'right': {
        // kehadiran >= 80
        'feature': 'nilai_tahfidz',
        'threshold': 70.0,
        'path': 'Apakah nilai tahfidz ≥ 70?',
        'left': {
          // tahfidz < 70
          'feature': 'progress_tahfidz',
          'threshold': 50.0,
          'path': 'Apakah progress hafalan ≥ 50%?',
          'left': {
            'result': 'TIDAK_LULUS',
            'probability': 0.35,
            'path': 'Nilai baik + Hadir + Tahfidz rendah → Tidak Lulus',
            'reason': 'Progress tahfidz dan nilai Al-Quran perlu ditingkatkan',
          },
          'right': {
            'result': 'LULUS',
            'probability': 0.65,
            'path': 'Nilai baik + Hadir + Progress hafalan cukup → Lulus Bersyarat',
            'reason': 'Lulus bersyarat, perlu meningkatkan nilai tahfidz',
          },
        },
        'right': {
          // tahfidz >= 70
          'feature': 'nilai_akhlak',
          'threshold': 80.0,
          'path': 'Apakah nilai akhlak ≥ 80?',
          'left': {
            'result': 'LULUS',
            'probability': 0.80,
            'path': 'Nilai baik + Hadir + Tahfidz baik + Akhlak cukup → Lulus',
            'reason': 'Santri memenuhi kriteria kelulusan standar',
          },
          'right': {
            'result': 'LULUS',
            'probability': 0.95,
            'path': 'Nilai baik + Hadir + Tahfidz baik + Akhlak terpuji → Lulus dengan Prestasi',
            'reason': 'Santri memenuhi semua kriteria kelulusan dengan sangat baik',
          },
        },
      },
    },
  };

  // -------------------------------------------------------
  // BOBOT FITUR (Feature Importance)
  // -------------------------------------------------------
  static const Map<String, double> _featureImportance = {
    'Rata-rata Nilai': 0.30,
    'Tingkat Kehadiran': 0.25,
    'Nilai Tahfidz': 0.20,
    'Nilai Akhlak': 0.15,
    'Progress Tahfidz': 0.07,
    'Pelanggaran Disiplin': 0.03,
  };

  // -------------------------------------------------------
  // FUNGSI UTAMA: PREDIKSI
  // -------------------------------------------------------
  static PrediksiResult prediksi({
    required double rataRataNilai,
    required double tingkatKehadiran,
    required double nilaiAkhlak,
    required double nilaiTahfidz,
    required int jumlahPelanggaran,
    required double progressTahfidz,
  }) {
    final pathList = <String>[];
    final result = _traverseTree(
      node: _tree,
      rataRataNilai: rataRataNilai,
      tingkatKehadiran: tingkatKehadiran,
      nilaiAkhlak: nilaiAkhlak,
      nilaiTahfidz: nilaiTahfidz,
      jumlahPelanggaran: jumlahPelanggaran.toDouble(),
      progressTahfidz: progressTahfidz,
      pathList: pathList,
    );

    final hasilPrediksi = result['result'] as String;
    final probabilitas = result['probability'] as double;
    final alasan = result['reason'] as String;

    // Hitung tingkat kepercayaan
    String tingkatKepercayaan;
    if (probabilitas >= 0.80) {
      tingkatKepercayaan = 'Tinggi';
    } else if (probabilitas >= 0.60) {
      tingkatKepercayaan = 'Sedang';
    } else {
      tingkatKepercayaan = 'Rendah';
    }

    // Generate rekomendasi
    final rekomendasi = _generateRekomendasi(
      hasilPrediksi: hasilPrediksi,
      rataRataNilai: rataRataNilai,
      tingkatKehadiran: tingkatKehadiran,
      nilaiAkhlak: nilaiAkhlak,
      nilaiTahfidz: nilaiTahfidz,
      jumlahPelanggaran: jumlahPelanggaran,
      progressTahfidz: progressTahfidz,
    );

    // Hitung skor kontribusi setiap fitur
    final nilaiFeature = <String, double>{
      'Rata-rata Nilai': _normalisasi(rataRataNilai, 0, 100) * _featureImportance['Rata-rata Nilai']!,
      'Tingkat Kehadiran': _normalisasi(tingkatKehadiran, 0, 100) * _featureImportance['Tingkat Kehadiran']!,
      'Nilai Tahfidz': _normalisasi(nilaiTahfidz, 0, 100) * _featureImportance['Nilai Tahfidz']!,
      'Nilai Akhlak': _normalisasi(nilaiAkhlak, 0, 100) * _featureImportance['Nilai Akhlak']!,
      'Progress Tahfidz': _normalisasi(progressTahfidz, 0, 100) * _featureImportance['Progress Tahfidz']!,
      'Pelanggaran Disiplin': (1 - _normalisasi(jumlahPelanggaran.toDouble(), 0, 20)) * _featureImportance['Pelanggaran Disiplin']!,
    };

    return PrediksiResult(
      hasilPrediksi: hasilPrediksi,
      probabilitasLulus: probabilitas,
      tingkatKepercayaan: tingkatKepercayaan,
      alasan: alasan,
      rekomendasiPeningkatan: rekomendasi,
      pathKeputusan: pathList.join(' → '),
      nilaiFeature: nilaiFeature,
      featureImportance: _featureImportance,
    );
  }

  // -------------------------------------------------------
  // TRAVERSE TREE REKURSIF
  // -------------------------------------------------------
  static Map<String, dynamic> _traverseTree({
    required Map<String, dynamic> node,
    required double rataRataNilai,
    required double tingkatKehadiran,
    required double nilaiAkhlak,
    required double nilaiTahfidz,
    required double jumlahPelanggaran,
    required double progressTahfidz,
    required List<String> pathList,
  }) {
    // Leaf node
    if (node.containsKey('result')) {
      pathList.add(node['path'] as String);
      return node;
    }

    final feature = node['feature'] as String;
    final threshold = node['threshold'] as double;
    final path = node['path'] as String;

    double featureValue;
    switch (feature) {
      case 'rata_rata_nilai':
        featureValue = rataRataNilai;
        break;
      case 'tingkat_kehadiran':
        featureValue = tingkatKehadiran;
        break;
      case 'nilai_akhlak':
        featureValue = nilaiAkhlak;
        break;
      case 'nilai_tahfidz':
        featureValue = nilaiTahfidz;
        break;
      case 'jumlah_pelanggaran':
        featureValue = jumlahPelanggaran;
        break;
      case 'progress_tahfidz':
        featureValue = progressTahfidz;
        break;
      default:
        featureValue = 0;
    }

    if (featureValue < threshold) {
      pathList.add('$path [TIDAK] ($featureValue < $threshold)');
      return _traverseTree(
        node: node['left'] as Map<String, dynamic>,
        rataRataNilai: rataRataNilai,
        tingkatKehadiran: tingkatKehadiran,
        nilaiAkhlak: nilaiAkhlak,
        nilaiTahfidz: nilaiTahfidz,
        jumlahPelanggaran: jumlahPelanggaran,
        progressTahfidz: progressTahfidz,
        pathList: pathList,
      );
    } else {
      pathList.add('$path [YA] ($featureValue ≥ $threshold)');
      return _traverseTree(
        node: node['right'] as Map<String, dynamic>,
        rataRataNilai: rataRataNilai,
        tingkatKehadiran: tingkatKehadiran,
        nilaiAkhlak: nilaiAkhlak,
        nilaiTahfidz: nilaiTahfidz,
        jumlahPelanggaran: jumlahPelanggaran,
        progressTahfidz: progressTahfidz,
        pathList: pathList,
      );
    }
  }

  // -------------------------------------------------------
  // GENERATE REKOMENDASI
  // -------------------------------------------------------
  static List<String> _generateRekomendasi({
    required String hasilPrediksi,
    required double rataRataNilai,
    required double tingkatKehadiran,
    required double nilaiAkhlak,
    required double nilaiTahfidz,
    required int jumlahPelanggaran,
    required double progressTahfidz,
  }) {
    final rekomendasi = <String>[];

    if (rataRataNilai < 70) {
      rekomendasi.add('📚 Tingkatkan prestasi akademik — target nilai rata-rata minimal 70. Ikuti program bimbingan belajar intensif.');
    }
    if (tingkatKehadiran < 80) {
      rekomendasi.add('🕐 Perbaiki kehadiran — tingkat absensi saat ini perlu ditingkatkan minimal 80%. Disiplin hadir setiap hari.');
    }
    if (nilaiAkhlak < 75) {
      rekomendasi.add('🌟 Perbaiki perilaku dan akhlak — ikuti program pembinaan karakter dan konseling dengan wali asrama.');
    }
    if (nilaiTahfidz < 70) {
      rekomendasi.add('📖 Tingkatkan nilai tahfidz Al-Quran — ikuti program muroja\'ah harian dan setoran hafalan rutin.');
    }
    if (jumlahPelanggaran > 3) {
      rekomendasi.add('⚠️ Kurangi pelanggaran tata tertib — patuhi peraturan pondok dan jaga kedisiplinan sehari-hari.');
    }
    if (progressTahfidz < 50) {
      rekomendasi.add('🔖 Perbanyak hafalan Al-Quran — targetkan progress hafalan minimal 50% dari target yang ditetapkan.');
    }

    if (hasilPrediksi == 'LULUS' && rekomendasi.isEmpty) {
      rekomendasi.add('✅ Pertahankan prestasi yang sudah baik dan jadilah contoh bagi santri lainnya.');
      rekomendasi.add('🏆 Tingkatkan terus kualitas hafalan dan pemahaman ilmu agama untuk meraih kelulusan dengan predikat terbaik.');
    }

    if (hasilPrediksi == 'TIDAK_LULUS') {
      rekomendasi.add('💪 Tetap semangat! Konsultasikan kendala belajar dengan ustadz/ustadzah wali kelas.');
      rekomendasi.add('🤝 Libatkan wali santri dalam mendukung proses belajar dan perbaikan di rumah saat liburan.');
    }

    return rekomendasi;
  }

  // -------------------------------------------------------
  // UTILITY
  // -------------------------------------------------------
  static double _normalisasi(double value, double min, double max) {
    if (max == min) return 0;
    return ((value - min) / (max - min)).clamp(0.0, 1.0);
  }

  static Map<String, double> getFeatureImportance() => _featureImportance;
}

// -------------------------------------------------------
// RESULT MODEL
// -------------------------------------------------------
class PrediksiResult {
  final String hasilPrediksi;
  final double probabilitasLulus;
  final String tingkatKepercayaan;
  final String alasan;
  final List<String> rekomendasiPeningkatan;
  final String pathKeputusan;
  final Map<String, double> nilaiFeature;
  final Map<String, double> featureImportance;

  PrediksiResult({
    required this.hasilPrediksi,
    required this.probabilitasLulus,
    required this.tingkatKepercayaan,
    required this.alasan,
    required this.rekomendasiPeningkatan,
    required this.pathKeputusan,
    required this.nilaiFeature,
    required this.featureImportance,
  });

  bool get isLulus => hasilPrediksi == 'LULUS';
}
