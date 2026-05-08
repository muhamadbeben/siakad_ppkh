import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/auth_service.dart';
import '../services/prediksi_service.dart';
import '../services/santri_service.dart';
import '../models/prediksi_model.dart';
import '../models/santri_model.dart';
import '../widgets/custom_textfield.dart';

class PrediksiScreen extends StatefulWidget {
  const PrediksiScreen({super.key});
  @override
  State<PrediksiScreen> createState() => _PrediksiScreenState();
}

class _PrediksiScreenState extends State<PrediksiScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  @override
  void initState() { super.initState(); _tabCtrl = TabController(length: 2, vsync: this); }
  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isWali = auth.currentUserModel?.isWaliSantri ?? false;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        title: const Text('Prediksi Kelulusan'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: const Color(0xFFD4A017),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [Tab(text: 'Hasil Prediksi'), Tab(text: 'Jalankan Prediksi')],
        ),
      ),
      body: TabBarView(controller: _tabCtrl, children: [
        _HasilPrediksiTab(auth: auth, isWali: isWali),
        isWali ? _waliView() : _JalankanPrediksiTab(auth: auth),
      ]),
    );
  }

  Widget _waliView() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade300),
    const SizedBox(height: 16),
    Text('Hanya Admin & Guru yang dapat\nmenjalankan prediksi', style: GoogleFonts.poppins(color: Colors.grey, textStyle: const TextStyle(height: 1.5)), textAlign: TextAlign.center),
  ]));
}

class _HasilPrediksiTab extends StatelessWidget {
  final AuthService auth;
  final bool isWali;
  const _HasilPrediksiTab({required this.auth, required this.isWali});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PrediksiModel>>(
      stream: isWali
        ? PrediksiService.streamPrediksiById(auth.currentUserModel?.santriId ?? '')
        : PrediksiService.streamSemuaPrediksi(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final list = snap.data!;
        if (list.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.psychology_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Belum ada data prediksi', style: GoogleFonts.poppins(color: Colors.grey)),
        ]));

        final lulus = list.where((p) => p.isLulus).length;
        return ListView(padding: const EdgeInsets.all(16), children: [
          // Summary card
          _buildSummary(lulus, list.length, context),
          const SizedBox(height: 16),
          // Chart
          _buildChart(lulus, list.length - lulus),
          const SizedBox(height: 16),
          Text('Detail Per Santri', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
          const SizedBox(height: 8),
          ...list.map((p) => _prediksiCard(p, context)),
        ]);
      },
    );
  }

  Widget _buildSummary(int lulus, int total, BuildContext ctx) {
    return Container(padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Ringkasan Prediksi', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
          Text('${total} Santri Diprediksi', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            _summaryChip(lulus, 'Lulus', Colors.green.shade400),
            const SizedBox(width: 8),
            _summaryChip(total - lulus, 'Tidak Lulus', Colors.red.shade400),
          ]),
        ])),
        CircularProgressIndicator(
          value: total == 0 ? 0 : lulus / total,
          backgroundColor: Colors.white.withOpacity(0.3),
          valueColor: const AlwaysStoppedAnimation(Color(0xFFD4A017)),
          strokeWidth: 8,
        ),
      ]),
    );
  }

  Widget _summaryChip(int count, String label, Color color) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
      child: Text('$count $label', style: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)));
  }

  Widget _buildChart(int lulus, int tidakLulus) {
    if (lulus == 0 && tidakLulus == 0) return const SizedBox.shrink();
    return Container(padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Distribusi Prediksi', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(height: 160, child: PieChart(PieChartData(
          sections: [
            PieChartSectionData(value: lulus.toDouble(), color: Colors.green.shade600, title: '$lulus\nLulus', radius: 60, titleStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            PieChartSectionData(value: tidakLulus.toDouble(), color: Colors.red.shade600, title: '$tidakLulus\nTidak', radius: 60, titleStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
          sectionsSpace: 4, centerSpaceRadius: 40,
        ))),
      ]),
    );
  }

  Widget _prediksiCard(PrediksiModel p, BuildContext ctx) {
    return Container(margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: p.isLulus ? Colors.green : Colors.red, width: 4)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: (p.isLulus ? Colors.green : Colors.red).withOpacity(0.1),
          child: Icon(p.isLulus ? Icons.check_circle : Icons.cancel, color: p.isLulus ? Colors.green : Colors.red, size: 22)),
        title: Text(p.santriNama, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('${p.kelas} • ${(p.probabilitasLulus * 100).toStringAsFixed(0)}% kemungkinan lulus', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
        trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: (p.isLulus ? Colors.green : Colors.red).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: Text(p.isLulus ? 'LULUS' : 'TIDAK', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: p.isLulus ? Colors.green.shade800 : Colors.red.shade800))),
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _featureRow('Rata-rata Nilai', '${p.rataRataNilai.toStringAsFixed(1)}'),
            _featureRow('Tingkat Kehadiran', '${p.tingkatKehadiran.toStringAsFixed(1)}%'),
            _featureRow('Nilai Tahfidz', '${p.nilaiTahfidz.toStringAsFixed(1)}'),
            _featureRow('Nilai Akhlak', '${p.nilaiAkhlak.toStringAsFixed(1)}'),
            _featureRow('Kepercayaan', p.tingkatKepercayaan),
            const Divider(),
            Text('Rekomendasi:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 4),
            ...p.rekomendasiPeningkatan.map((r) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(r, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade700)))),
          ])),
        ],
      ),
    );
  }

  Widget _featureRow(String label, String value) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
      Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
    ]));
  }
}

class _JalankanPrediksiTab extends StatefulWidget {
  final AuthService auth;
  const _JalankanPrediksiTab({required this.auth});
  @override
  State<_JalankanPrediksiTab> createState() => _JalankanPrediksiTabState();
}

class _JalankanPrediksiTabState extends State<_JalankanPrediksiTab> {
  final _formKey = GlobalKey<FormState>();
  SantriModel? _selectedSantri;
  List<SantriModel> _santriList = [];
  final _kehadiranCtrl = TextEditingController();
  final _akhlakCtrl = TextEditingController();
  final _tahfidzCtrl = TextEditingController();
  final _pelanggaranCtrl = TextEditingController(text: '0');
  final _progressCtrl = TextEditingController();
  String _tahunAjaran = '2024/2025';
  bool _loading = false;
  PrediksiModel? _hasilPrediksi;

  @override
  void initState() { super.initState(); _loadSantri(); }

  Future<void> _loadSantri() async {
    SantriService.streamSemuaSantri().first.then((list) { if (mounted) setState(() => _santriList = list); });
  }

  @override
  void dispose() {
    for (final c in [_kehadiranCtrl, _akhlakCtrl, _tahfidzCtrl, _pelanggaranCtrl, _progressCtrl]) c.dispose();
    super.dispose();
  }

  Future<void> _prediksi() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSantri == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih santri terlebih dahulu'))); return; }
    setState(() { _loading = true; _hasilPrediksi = null; });
    try {
      final result = await PrediksiService.jalankanPrediksi(
        santri: _selectedSantri!,
        tingkatKehadiran: double.parse(_kehadiranCtrl.text),
        nilaiAkhlak: double.parse(_akhlakCtrl.text),
        nilaiTahfidz: double.parse(_tahfidzCtrl.text),
        jumlahPelanggaran: int.parse(_pelanggaranCtrl.text),
        progressTahfidz: double.parse(_progressCtrl.text),
        tahunAjaran: _tahunAjaran,
        dibuatOleh: widget.auth.currentUserModel?.nama ?? '',
      );
      if (mounted) setState(() { _hasilPrediksi = result; _loading = false; });
    } catch (e) {
      if (mounted) { setState(() => _loading = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red)); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Petunjuk
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF1B5E20).withOpacity(0.05), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF1B5E20).withOpacity(0.2))),
        child: Row(children: [const Icon(Icons.info_outline, color: Color(0xFF1B5E20), size: 20), const SizedBox(width: 12), Expanded(child: Text('Isi semua data untuk menjalankan algoritma Decision Tree dan mendapatkan prediksi kelulusan santri.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700)))])),
      const SizedBox(height: 16),
      Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pilih Santri', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        const SizedBox(height: 8),
        CustomDropdownField<SantriModel?>(value: _selectedSantri, label: 'Santri', prefixIcon: Icons.person,
          items: _santriList.map((s) => DropdownMenuItem(value: s, child: Text('${s.nama} (${s.kelas})', style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: (v) => setState(() => _selectedSantri = v)),
        const SizedBox(height: 16),
        Text('Parameter Prediksi', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        const SizedBox(height: 8),
        _inputCard('📊 Data Akademik', [
          Row(children: [
            Expanded(child: _numField(_kehadiranCtrl, 'Kehadiran (%)', 'Contoh: 85')),
            const SizedBox(width: 12),
            Expanded(child: _numField(_tahfidzCtrl, 'Nilai Tahfidz', 'Contoh: 78')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _numField(_akhlakCtrl, 'Nilai Akhlak', 'Contoh: 80')),
            const SizedBox(width: 12),
            Expanded(child: _numField(_progressCtrl, 'Progress Hafalan (%)', 'Contoh: 60')),
          ]),
          const SizedBox(height: 12),
          _numField(_pelanggaranCtrl, 'Jumlah Pelanggaran', 'Contoh: 2', isInt: true),
        ]),
        const SizedBox(height: 12),
        _inputCard('📅 Tahun Ajaran', [
          CustomDropdownField<String>(value: _tahunAjaran, label: 'Tahun Ajaran', prefixIcon: Icons.calendar_today,
            items: ['2024/2025', '2023/2024', '2022/2023'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _tahunAjaran = v!)),
        ]),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, height: 56, child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ElevatedButton.icon(
            onPressed: _prediksi,
            icon: const Icon(Icons.psychology),
            label: Text('JALANKAN PREDIKSI DECISION TREE', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))))),
      ])),
      if (_hasilPrediksi != null) ...[
        const SizedBox(height: 24),
        _buildHasil(_hasilPrediksi!),
      ],
    ]);
  }

  Widget _numField(TextEditingController ctrl, String label, String hint, {bool isInt = false}) {
    return CustomTextField(
      controller: ctrl, label: label, hint: hint,
      keyboardType: TextInputType.number,
      validator: (v) {
        if (v == null || v.isEmpty) return 'Wajib diisi';
        final n = double.tryParse(v);
        if (n == null) return 'Angka valid';
        if (!isInt && (n < 0 || n > 100)) return '0-100';
        if (isInt && n < 0) return 'Min 0';
        return null;
      },
    );
  }

  Widget _inputCard(String title, List<Widget> children) {
    return Container(padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
        const SizedBox(height: 12),
        ...children,
      ]));
  }

  Widget _buildHasil(PrediksiModel p) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: p.isLulus ? [Colors.green.shade700, Colors.green.shade900] : [Colors.red.shade700, Colors.red.shade900]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: (p.isLulus ? Colors.green : Colors.red).withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(p.isLulus ? Icons.check_circle : Icons.cancel, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('HASIL PREDIKSI', style: GoogleFonts.poppins(color: Colors.white60, fontSize: 11)),
            Text(p.isLulus ? 'LULUS' : 'TIDAK LULUS', style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          ])),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: Text('${(p.probabilitasLulus * 100).toStringAsFixed(0)}%', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
        ]),
        const SizedBox(height: 16),
        Container(height: 1, color: Colors.white.withOpacity(0.2)),
        const SizedBox(height: 16),
        Text('Kepercayaan: ${p.tingkatKepercayaan}', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Text('Rekomendasi:', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        ...p.rekomendasiPeningkatan.map((r) => Padding(padding: const EdgeInsets.only(bottom: 6),
          child: Text(r, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)))),
      ]),
    );
  }
}
