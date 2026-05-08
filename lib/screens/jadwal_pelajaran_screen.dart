import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/jadwal_pelajaran_service.dart';
import '../models/jadwal_pelajaran_model.dart';
import '../models/santri_model.dart';
import '../models/nilai_model.dart';
import '../widgets/custom_textfield.dart';

class JadwalPelajaranScreen extends StatefulWidget {
  const JadwalPelajaranScreen({super.key});
  @override
  State<JadwalPelajaranScreen> createState() => _JadwalPelajaranScreenState();
}

class _JadwalPelajaranScreenState extends State<JadwalPelajaranScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedKelas = '1A';
  String _semester = '1';
  String _tahunAjaran = '2024/2025';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: JadwalPelajaranModel.hariList.length, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isAdmin = auth.currentUserModel?.isAdmin ?? false;
    final isGuru = auth.currentUserModel?.isGuru ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        title: const Text('Jadwal Pelajaran'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune, color: Colors.white),
            onSelected: (v) {
              if (v.startsWith('kelas:')) setState(() => _selectedKelas = v.substring(6));
              else if (v.startsWith('sem:')) setState(() => _semester = v.substring(4));
            },
            itemBuilder: (_) => [
              const PopupMenuItem(enabled: false, child: Text('Pilih Kelas', style: TextStyle(fontWeight: FontWeight.bold))),
              ...SantriModel.kelasList.map((k) => PopupMenuItem(value: 'kelas:$k', child: Text('Kelas $k'))),
              const PopupMenuItem(enabled: false, child: Text('Semester', style: TextStyle(fontWeight: FontWeight.bold))),
              const PopupMenuItem(value: 'sem:1', child: Text('Semester 1')),
              const PopupMenuItem(value: 'sem:2', child: Text('Semester 2')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: const Color(0xFFD4A017),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: JadwalPelajaranModel.hariList.map((h) => Tab(text: h)).toList(),
        ),
      ),
      body: Column(children: [
        Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            const Icon(Icons.class_, size: 16, color: Color(0xFF1B5E20)),
            const SizedBox(width: 8),
            Text('Kelas $_selectedKelas | Semester $_semester | $_tahunAjaran',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700)),
          ])),
        Expanded(child: StreamBuilder<List<JadwalPelajaranModel>>(
          stream: JadwalPelajaranService.streamJadwalByKelas(
            kelas: _selectedKelas, semester: _semester, tahunAjaran: _tahunAjaran),
          builder: (ctx, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final allJadwal = snap.data!;
            return TabBarView(
              controller: _tabCtrl,
              children: JadwalPelajaranModel.hariList.map((hari) {
                final jadwalHari = allJadwal.where((j) => j.hari == hari).toList();
                return _buildHariView(jadwalHari, hari, isAdmin, isGuru, auth);
              }).toList(),
            );
          },
        )),
      ]),
      floatingActionButton: (isAdmin || isGuru) ? FloatingActionButton.extended(
        onPressed: () => _showForm(context, null, auth),
        backgroundColor: const Color(0xFF1B5E20),
        icon: const Icon(Icons.add),
        label: Text('Tambah Jadwal', style: GoogleFonts.poppins()),
      ) : null,
    );
  }

  Widget _buildHariView(List<JadwalPelajaranModel> jadwalList, String hari, bool isAdmin, bool isGuru, AuthService auth) {
    if (jadwalList.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.event_busy, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        Text('Tidak ada jadwal $hari', style: GoogleFonts.poppins(color: Colors.grey)),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jadwalList.length,
      itemBuilder: (_, i) => _jadwalCard(jadwalList[i], isAdmin, isGuru, auth),
    );
  }

  Widget _jadwalCard(JadwalPelajaranModel j, bool isAdmin, bool isGuru, AuthService auth) {
    final colors = [
      Colors.blue.shade700, Colors.green.shade700, Colors.purple.shade700,
      Colors.orange.shade700, Colors.teal.shade700, Colors.red.shade700,
    ];
    final color = colors[NilaiModel.mataPelajaranList.indexOf(j.mataPelajaran) % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Row(children: [
        Container(width: 6, height: 80, decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)))),
        const SizedBox(width: 12),
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(j.mataPelajaran, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.grey.shade800))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('${j.jamMulai} - ${j.jamSelesai}', style: GoogleFonts.poppins(fontSize: 11, color: color, fontWeight: FontWeight.w600))),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              Icon(Icons.person_outline, size: 13, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(j.guruNama, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)),
              const SizedBox(width: 12),
              Icon(Icons.room_outlined, size: 13, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(j.ruangan, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)),
            ]),
            const SizedBox(height: 4),
            Text(j.durasiMenit, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade400)),
          ]),
        )),
        if (isAdmin || isGuru) PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
          onSelected: (v) {
            if (v == 'edit') _showForm(context, j, auth);
            if (v == 'delete') _confirmDelete(j.id);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')])),
            const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Hapus', style: TextStyle(color: Colors.red))])),
          ],
        ),
      ]),
    );
  }

  void _confirmDelete(String id) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Hapus Jadwal'),
      content: const Text('Hapus jadwal ini?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () { Navigator.pop(context); JadwalPelajaranService.deleteJadwal(id); },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Hapus')),
      ],
    ));
  }

  void _showForm(BuildContext context, JadwalPelajaranModel? jadwal, AuthService auth) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => JadwalFormBottomSheet(
        jadwal: jadwal, auth: auth,
        kelas: _selectedKelas, semester: _semester, tahunAjaran: _tahunAjaran,
      ),
    );
  }
}

class JadwalFormBottomSheet extends StatefulWidget {
  final JadwalPelajaranModel? jadwal;
  final AuthService auth;
  final String kelas, semester, tahunAjaran;
  const JadwalFormBottomSheet({super.key, this.jadwal, required this.auth, required this.kelas, required this.semester, required this.tahunAjaran});
  @override
  State<JadwalFormBottomSheet> createState() => _JadwalFormBottomSheetState();
}

class _JadwalFormBottomSheetState extends State<JadwalFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ruanganCtrl;
  String _mapel = NilaiModel.mataPelajaranList.first;
  String _hari = JadwalPelajaranModel.hariList.first;
  String _jamMulai = '07:00';
  String _jamSelesai = '08:00';
  String _kelas = '1A';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final j = widget.jadwal;
    _ruanganCtrl = TextEditingController(text: j?.ruangan ?? '');
    _kelas = widget.kelas;
    if (j != null) {
      _mapel = j.mataPelajaran;
      _hari = j.hari;
      _jamMulai = j.jamMulai;
      _jamSelesai = j.jamSelesai;
      _kelas = j.kelas;
    }
  }

  @override
  void dispose() { _ruanganCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = widget.auth.currentUserModel;
      final konflik = await JadwalPelajaranService.cekKonflik(
        kelas: _kelas, hari: _hari, jamMulai: _jamMulai,
        jamSelesai: _jamSelesai, tahunAjaran: widget.tahunAjaran,
        semester: widget.semester, excludeId: widget.jadwal?.id,
      );
      if (konflik) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jadwal konflik dengan jadwal lain!'), backgroundColor: Colors.orange));
        setState(() => _loading = false);
        return;
      }
      final now = DateTime.now();
      if (widget.jadwal == null) {
        final j = JadwalPelajaranModel(id: '', mataPelajaran: _mapel, kelas: _kelas, hari: _hari, jamMulai: _jamMulai, jamSelesai: _jamSelesai, guruId: user?.id ?? '', guruNama: user?.nama ?? '', ruangan: _ruanganCtrl.text, tahunAjaran: widget.tahunAjaran, semester: widget.semester, createdAt: now);
        await JadwalPelajaranService.tambahJadwal(j);
      } else {
        await JadwalPelajaranService.updateJadwal(widget.jadwal!.id, {'mata_pelajaran': _mapel, 'kelas': _kelas, 'hari': _hari, 'jam_mulai': _jamMulai, 'jam_selesai': _jamSelesai, 'ruangan': _ruanganCtrl.text});
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(widget.jadwal == null ? 'Tambah Jadwal' : 'Edit Jadwal',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          CustomDropdownField<String>(value: _mapel, label: 'Mata Pelajaran', prefixIcon: Icons.book_outlined,
            items: NilaiModel.mataPelajaranList.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) => setState(() => _mapel = v!)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: CustomDropdownField<String>(value: _kelas, label: 'Kelas', prefixIcon: Icons.class_,
              items: SantriModel.kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
              onChanged: (v) => setState(() => _kelas = v!))),
            const SizedBox(width: 12),
            Expanded(child: CustomDropdownField<String>(value: _hari, label: 'Hari', prefixIcon: Icons.calendar_today,
              items: JadwalPelajaranModel.hariList.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
              onChanged: (v) => setState(() => _hari = v!))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: CustomDropdownField<String>(value: _jamMulai, label: 'Jam Mulai', prefixIcon: Icons.access_time,
              items: JadwalPelajaranModel.jamList.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
              onChanged: (v) => setState(() => _jamMulai = v!))),
            const SizedBox(width: 12),
            Expanded(child: CustomDropdownField<String>(value: _jamSelesai, label: 'Jam Selesai', prefixIcon: Icons.access_time_filled,
              items: JadwalPelajaranModel.jamList.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
              onChanged: (v) => setState(() => _jamSelesai = v!))),
          ]),
          const SizedBox(height: 12),
          CustomTextField(controller: _ruanganCtrl, label: 'Ruangan', prefixIcon: Icons.room_outlined,
            validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(onPressed: _save,
                child: Text(widget.jadwal == null ? 'Simpan Jadwal' : 'Update Jadwal',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
          const SizedBox(height: 8),
        ]))),
      ),
    );
  }
}
