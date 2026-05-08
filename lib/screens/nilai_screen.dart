import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/nilai_service.dart';
import '../services/santri_service.dart';
import '../models/nilai_model.dart';
import '../models/santri_model.dart';
import '../widgets/custom_textfield.dart';

class NilaiScreen extends StatefulWidget {
  const NilaiScreen({super.key});
  @override
  State<NilaiScreen> createState() => _NilaiScreenState();
}

class _NilaiScreenState extends State<NilaiScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedKelas = '1A';
  String _selectedSemester = '1';
  String _tahunAjaran = '2024/2025';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: SantriModel.kelasList.length, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isGuru = auth.currentUserModel?.isGuru ?? false;
    final isAdmin = auth.currentUserModel?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        title: const Text('Input Nilai'),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: const Color(0xFFD4A017),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: SantriModel.kelasList.map((k) => Tab(text: 'Kelas $k')).toList(),
          onTap: (i) => setState(() => _selectedKelas = SantriModel.kelasList[i]),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onSelected: (v) {
              if (v.startsWith('sem:')) setState(() => _selectedSemester = v.substring(4));
              else setState(() => _tahunAjaran = v);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(enabled: false, child: Text('Semester', style: TextStyle(fontWeight: FontWeight.bold))),
              ...[('sem:1', 'Semester 1'), ('sem:2', 'Semester 2')].map((e) => PopupMenuItem(value: e.$1, child: Text(e.$2))),
              const PopupMenuItem(enabled: false, child: Text('Tahun Ajaran', style: TextStyle(fontWeight: FontWeight.bold))),
              ...['2024/2025', '2023/2024', '2022/2023'].map((t) => PopupMenuItem(value: t, child: Text(t))),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Icon(Icons.info_outline, size: 16, color: Colors.grey.shade500),
            const SizedBox(width: 8),
            Text('Semester $_selectedSemester | TA: $_tahunAjaran',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
          ])),
        Expanded(child: StreamBuilder<List<NilaiModel>>(
          stream: NilaiService.streamNilaiByKelas(kelas: _selectedKelas, semester: _selectedSemester, tahunAjaran: _tahunAjaran),
          builder: (ctx, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final nilaiList = snap.data!;
            return StreamBuilder<List<SantriModel>>(
              stream: SantriService.streamSantriByKelas(_selectedKelas),
              builder: (ctx, sSnap) {
                if (!sSnap.hasData) return const Center(child: CircularProgressIndicator());
                final santriList = sSnap.data!;
                if (santriList.isEmpty) return Center(child: Text('Belum ada santri di kelas ini', style: GoogleFonts.poppins(color: Colors.grey)));
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: santriList.length,
                  itemBuilder: (_, i) {
                    final santri = santriList[i];
                    final nilaiSantri = nilaiList.where((n) => n.santriId == santri.id).toList();
                    return _santriNilaiCard(santri, nilaiSantri, auth, isAdmin || isGuru);
                  },
                );
              },
            );
          },
        )),
      ]),
      floatingActionButton: (isAdmin || isGuru) ? FloatingActionButton.extended(
        onPressed: () => _showFormNilai(context, null, null, auth),
        backgroundColor: const Color(0xFF1B5E20),
        icon: const Icon(Icons.add), label: Text('Input Nilai', style: GoogleFonts.poppins()),
      ) : null,
    );
  }

  Widget _santriNilaiCard(SantriModel santri, List<NilaiModel> nilaiList, AuthService auth, bool canEdit) {
    final avg = nilaiList.isEmpty ? 0.0 : nilaiList.fold(0.0, (s, n) => s + n.nilaiAkhir) / nilaiList.length;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1),
          child: Text(santri.nama[0], style: GoogleFonts.poppins(color: const Color(0xFF1B5E20), fontWeight: FontWeight.bold))),
        title: Text(santri.nama, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('Rata-rata: ${avg.toStringAsFixed(1)} | ${nilaiList.length} mapel', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: _avgColor(avg).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(avg.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: _avgColor(avg)))),
          if (canEdit) IconButton(icon: const Icon(Icons.add_circle, color: Color(0xFF1B5E20)), onPressed: () => _showFormNilai(context, santri, null, auth)),
        ]),
        children: [
          if (nilaiList.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text('Belum ada nilai', style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)))
          else
            ...nilaiList.map((n) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
              title: Text(n.mataPelajaran, style: GoogleFonts.poppins(fontSize: 12)),
              subtitle: Text('Harian: ${n.nilaiHarian} | UTS: ${n.nilaiUTS} | UAS: ${n.nilaiUAS}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: _avgColor(n.nilaiAkhir).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text('${n.nilaiAkhir.toStringAsFixed(1)} (${n.kategoriNilai})', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: _avgColor(n.nilaiAkhir)))),
                if (canEdit) IconButton(icon: const Icon(Icons.edit, size: 16, color: Colors.grey), onPressed: () => _showFormNilai(context, santri, n, auth)),
              ]),
            )),
        ],
      ),
    );
  }

  Color _avgColor(double v) => v >= 80 ? Colors.green.shade700 : v >= 70 ? Colors.orange.shade700 : Colors.red.shade700;

  void _showFormNilai(BuildContext context, SantriModel? santri, NilaiModel? nilai, AuthService auth) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => NilaiFormBottomSheet(santri: santri, nilai: nilai, auth: auth, semester: _selectedSemester, tahunAjaran: _tahunAjaran, kelas: _selectedKelas),
    );
  }
}

class NilaiFormBottomSheet extends StatefulWidget {
  final SantriModel? santri;
  final NilaiModel? nilai;
  final AuthService auth;
  final String semester, tahunAjaran, kelas;
  const NilaiFormBottomSheet({super.key, this.santri, this.nilai, required this.auth, required this.semester, required this.tahunAjaran, required this.kelas});
  @override
  State<NilaiFormBottomSheet> createState() => _NilaiFormBottomSheetState();
}

class _NilaiFormBottomSheetState extends State<NilaiFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _harianCtrl, _utsCtrl, _uasCtrl;
  String _mapel = NilaiModel.mataPelajaranList.first;
  SantriModel? _selectedSantri;
  List<SantriModel> _santriList = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final n = widget.nilai;
    _harianCtrl = TextEditingController(text: n != null ? '${n.nilaiHarian}' : '');
    _utsCtrl = TextEditingController(text: n != null ? '${n.nilaiUTS}' : '');
    _uasCtrl = TextEditingController(text: n != null ? '${n.nilaiUAS}' : '');
    if (n != null) _mapel = n.mataPelajaran;
    _selectedSantri = widget.santri;
    if (widget.santri == null) _loadSantri();
  }

  Future<void> _loadSantri() async {
    final stream = SantriService.streamSantriByKelas(widget.kelas);
    stream.first.then((list) { if (mounted) setState(() => _santriList = list); });
  }

  @override
  void dispose() { _harianCtrl.dispose(); _utsCtrl.dispose(); _uasCtrl.dispose(); super.dispose(); }

  double _parseVal(String s) => double.tryParse(s) ?? 0;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSantri == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih santri terlebih dahulu'))); return; }
    setState(() => _loading = true);
    try {
      final now = DateTime.now();
      final user = widget.auth.currentUserModel;
      if (widget.nilai == null) {
        final n = NilaiModel(id: '', santriId: _selectedSantri!.id, santriNama: _selectedSantri!.nama, mataPelajaran: _mapel, kelas: widget.kelas, semester: widget.semester, tahunAjaran: widget.tahunAjaran, nilaiHarian: _parseVal(_harianCtrl.text), nilaiUTS: _parseVal(_utsCtrl.text), nilaiUAS: _parseVal(_uasCtrl.text), guruId: user?.id ?? '', guruNama: user?.nama ?? '', createdAt: now, updatedAt: now);
        await NilaiService.tambahNilai(n);
      } else {
        await NilaiService.updateNilai(widget.nilai!.id, {'mata_pelajaran': _mapel, 'nilai_harian': _parseVal(_harianCtrl.text), 'nilai_uts': _parseVal(_utsCtrl.text), 'nilai_uas': _parseVal(_uasCtrl.text)});
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final preview = (_parseVal(_harianCtrl.text) * 0.4) + (_parseVal(_utsCtrl.text) * 0.3) + (_parseVal(_uasCtrl.text) * 0.3);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(widget.nilai == null ? 'Input Nilai' : 'Edit Nilai', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 12),
          if (widget.santri == null) CustomDropdownField<SantriModel?>(value: _selectedSantri, label: 'Pilih Santri', prefixIcon: Icons.person,
            items: _santriList.map((s) => DropdownMenuItem(value: s, child: Text(s.nama))).toList(),
            onChanged: (v) => setState(() => _selectedSantri = v)),
          if (widget.santri != null) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF1B5E20).withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [const Icon(Icons.person, color: Color(0xFF1B5E20), size: 18), const SizedBox(width: 8), Text(widget.santri!.nama, style: GoogleFonts.poppins(fontWeight: FontWeight.w600))])),
          const SizedBox(height: 12),
          CustomDropdownField<String>(value: _mapel, label: 'Mata Pelajaran', prefixIcon: Icons.book_outlined,
            items: NilaiModel.mataPelajaranList.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) => setState(() => _mapel = v!)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _nilaiField(_harianCtrl, 'Nilai Harian')),
            const SizedBox(width: 8),
            Expanded(child: _nilaiField(_utsCtrl, 'Nilai UTS')),
            const SizedBox(width: 8),
            Expanded(child: _nilaiField(_uasCtrl, 'Nilai UAS')),
          ]),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: Listenable.merge([_harianCtrl, _utsCtrl, _uasCtrl]),
            builder: (_, __) {
              final val = (_parseVal(_harianCtrl.text) * 0.4) + (_parseVal(_utsCtrl.text) * 0.3) + (_parseVal(_uasCtrl.text) * 0.3);
              final cat = val >= 90 ? 'A' : val >= 80 ? 'B' : val >= 70 ? 'C' : val >= 60 ? 'D' : 'E';
              return Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Nilai Akhir (40%H+30%UTS+30%UAS)', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                  Text('${val.toStringAsFixed(1)} ($cat)', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF1B5E20))),
                ]));
            },
          ),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50, child: _loading ? const Center(child: CircularProgressIndicator()) :
            ElevatedButton(onPressed: _save, child: Text(widget.nilai == null ? 'Simpan Nilai' : 'Update Nilai', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
          const SizedBox(height: 8),
        ]))),
      ),
    );
  }

  Widget _nilaiField(TextEditingController ctrl, String label) {
    return CustomTextField(
      controller: ctrl,
      label: label,
      keyboardType: TextInputType.number,
      onChanged: (_) => setState(() {}),
      validator: (v) {
        final n = double.tryParse(v ?? '');
        if (n == null) return 'Angka 0-100';
        if (n < 0 || n > 100) return '0-100';
        return null;
      },
    );
  }
}
