import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/auth_service.dart';
import '../services/prediksi_service.dart';
import '../services/santri_service.dart';
import '../services/nilai_service.dart';
import '../models/prediksi_model.dart';
import '../models/santri_model.dart';
import '../services/laporan_pdf_service.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});
  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _tahunAjaran = '2024/2025';
  String _filterKelas = '';
  bool _loadingStats = true;
  Map<String, dynamic> _prediksiStats = {};
  Map<String, int> _santriStats = {};
  List<PrediksiModel> _prediksiList = [];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _loadData() async {
    setState(() => _loadingStats = true);
    try {
      final pStats = await PrediksiService.getStatistikPrediksi(_tahunAjaran);
      final sStats = await SantriService.getStatistikSantri();
      final pList = await PrediksiService.streamSemuaPrediksi().first;
      if (mounted) setState(() {
        _prediksiStats = pStats;
        _santriStats = sStats;
        _prediksiList = pList;
        _loadingStats = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingStats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        title: const Text('Laporan & Analisis'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            tooltip: 'Ekspor PDF',
            onSelected: (v) => _exportPdf(v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'prediksi', child: Text('Laporan Prediksi')),
              const PopupMenuItem(value: 'rekap', child: Text('Rekap Santri')),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onSelected: (v) { setState(() => _tahunAjaran = v); _loadData(); },
            itemBuilder: (_) => ['2024/2025', '2023/2024', '2022/2023'].map((t) => PopupMenuItem(value: t, child: Text(t))).toList(),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: const Color(0xFFD4A017),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [Tab(text: 'Ringkasan'), Tab(text: 'Prediksi'), Tab(text: 'Nilai')],
        ),
      ),
      body: _loadingStats
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(controller: _tabCtrl, children: [
            _buildRingkasan(),
            _buildPrediksiTab(),
            _buildNilaiTab(),
          ]),
    );
  }

  Widget _buildRingkasan() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        // Header card
        Container(padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pondok Pesantren Khoirul Huda', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
            Text('Laporan Tahun Ajaran $_tahunAjaran', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _headerStat('Total Santri', '${_santriStats['total'] ?? 0}', Colors.white),
              _headerStat('Santri Aktif', '${_santriStats['aktif'] ?? 0}', Colors.lightGreenAccent),
              _headerStat('Prediksi Lulus', '${_prediksiStats['lulus'] ?? 0}', const Color(0xFFD4A017)),
            ]),
          ])),
        const SizedBox(height: 20),
        // Statistik santri by kelas
        Text('Distribusi Santri per Kelas', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        const SizedBox(height: 12),
        _buildKelasChart(),
        const SizedBox(height: 20),
        // Gender distribution
        Text('Distribusi Gender', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        const SizedBox(height: 12),
        _buildGenderCard(),
        const SizedBox(height: 20),
        // Prediksi ringkasan
        Text('Ringkasan Prediksi', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        const SizedBox(height: 12),
        _buildPrediksiRingkasan(),
      ]),
    );
  }

  Widget _headerStat(String label, String value, Color color) {
    return Column(children: [
      Text(value, style: GoogleFonts.poppins(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      Text(label, style: GoogleFonts.poppins(color: Colors.white60, fontSize: 11)),
    ]);
  }

  Widget _buildKelasChart() {
    final kelasList = SantriModel.kelasList;
    final bars = kelasList.asMap().entries.map((e) {
      final count = _santriStats['kelas_${e.value}'] ?? 0;
      return BarChartGroupData(x: e.key, barRods: [
        BarChartRodData(toY: count.toDouble(), color: const Color(0xFF1B5E20), width: 28, borderRadius: BorderRadius.circular(6)),
      ]);
    }).toList();

    return Container(padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Jumlah Santri per Kelas', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 20),
        SizedBox(height: 180, child: BarChart(BarChartData(
          barGroups: bars,
          gridData: FlGridData(show: true, horizontalInterval: 5, getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.shade200)),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) => Text(kelasList[v.toInt()], style: GoogleFonts.poppins(fontSize: 10)))),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: GoogleFonts.poppins(fontSize: 10)), reservedSize: 28)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ))),
      ]));
  }

  Widget _buildGenderCard() {
    final l = _santriStats['laki_laki'] ?? 0;
    final p = _santriStats['perempuan'] ?? 0;
    final total = l + p;
    return Container(padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Row(children: [
        Expanded(child: Column(children: [
          Text('$l', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
          Text('Laki-laki', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          Text('${total == 0 ? 0 : (l / total * 100).toStringAsFixed(0)}%', style: GoogleFonts.poppins(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.w600)),
        ])),
        Container(width: 1, height: 60, color: Colors.grey.shade200),
        Expanded(child: Column(children: [
          Text('$p', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.pink.shade700)),
          Text('Perempuan', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          Text('${total == 0 ? 0 : (p / total * 100).toStringAsFixed(0)}%', style: GoogleFonts.poppins(fontSize: 12, color: Colors.pink, fontWeight: FontWeight.w600)),
        ])),
      ]));
  }

  Widget _buildPrediksiRingkasan() {
    final lulus = _prediksiStats['lulus'] ?? 0;
    final tidakLulus = _prediksiStats['tidak_lulus'] ?? 0;
    final persen = _prediksiStats['persentase_lulus'] ?? 0.0;
    return Container(padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _prediksiStat('$lulus', 'Prediksi Lulus', Colors.green.shade700),
          _prediksiStat('$tidakLulus', 'Tidak Lulus', Colors.red.shade700),
          _prediksiStat('${persen.toStringAsFixed(1)}%', 'Tingkat Lulus', const Color(0xFFD4A017)),
        ]),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (lulus + tidakLulus) == 0 ? 0 : lulus / (lulus + tidakLulus),
            backgroundColor: Colors.red.shade100,
            valueColor: AlwaysStoppedAnimation(Colors.green.shade600),
            minHeight: 12,
          )),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('0%', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
          Text('Target Kelulusan: 80%', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
          Text('100%', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
        ]),
      ]));
  }

  Widget _prediksiStat(String value, String label, Color color) {
    return Column(children: [
      Text(value, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
    ]);
  }

  Widget _buildPrediksiTab() {
    if (_prediksiList.isEmpty) return Center(child: Text('Belum ada data prediksi', style: GoogleFonts.poppins(color: Colors.grey)));

    // Feature importance chart
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Feature Importance Decision Tree', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Bobot kontribusi setiap variabel dalam prediksi', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 16),
          ...[
            ('Rata-rata Nilai', 0.30, Colors.blue.shade700),
            ('Tingkat Kehadiran', 0.25, Colors.green.shade700),
            ('Nilai Tahfidz', 0.20, Colors.purple.shade700),
            ('Nilai Akhlak', 0.15, Colors.orange.shade700),
            ('Progress Tahfidz', 0.07, Colors.teal.shade700),
            ('Pelanggaran Disiplin', 0.03, Colors.red.shade700),
          ].map((item) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(item.$1, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700)),
              Text('${(item.$2 * 100).toStringAsFixed(0)}%', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: item.$3)),
            ]),
            const SizedBox(height: 4),
            ClipRRect(borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: item.$2, backgroundColor: item.$3.withOpacity(0.1), valueColor: AlwaysStoppedAnimation(item.$3), minHeight: 8)),
          ]))),
        ])),
      const SizedBox(height: 16),
      // Tabel prediksi
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Data Prediksi Santri', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._prediksiList.take(10).map((p) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
            Expanded(child: Text(p.santriNama, style: GoogleFonts.poppins(fontSize: 12))),
            Text(p.kelas, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
            const SizedBox(width: 12),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: (p.isLulus ? Colors.green : Colors.red).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(p.isLulus ? 'LULUS' : 'TIDAK', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: p.isLulus ? Colors.green.shade800 : Colors.red.shade800))),
          ]))),
        ])),
    ]);
  }

  Widget _buildNilaiTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Analisis Nilai per Mata Pelajaran', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, double>>(
            future: NilaiService.getRekap(kelas: '1A', tahunAjaran: _tahunAjaran, semester: '1'),
            builder: (ctx, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final data = snap.data!;
              if (data.isEmpty) return Text('Belum ada data nilai', style: GoogleFonts.poppins(color: Colors.grey));
              return Column(children: data.entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(e.key, style: GoogleFonts.poppins(fontSize: 12))),
                  Text(e.value.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: e.value >= 75 ? Colors.green.shade700 : Colors.red.shade700)),
                ]),
                const SizedBox(height: 4),
                ClipRRect(borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: e.value / 100, backgroundColor: Colors.grey.shade100, valueColor: AlwaysStoppedAnimation(e.value >= 75 ? Colors.green.shade600 : Colors.red.shade400), minHeight: 8)),
              ]))).toList());
            },
          ),
        ])),
    ]);
  }

  void _exportPdf(String type) async {
    if (type == 'prediksi') {
      await LaporanPdfService.cetakLaporanPrediksi(prediksiList: _prediksiList, tahunAjaran: _tahunAjaran, kelas: _filterKelas);
    } else {
      await LaporanPdfService.cetakRekapKelas(santriList: [], statistik: _santriStats, tahunAjaran: _tahunAjaran);
    }
  }
}
