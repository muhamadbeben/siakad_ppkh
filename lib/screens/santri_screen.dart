import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/santri_service.dart';
import '../models/santri_model.dart';
import '../widgets/custom_textfield.dart';

class SantriScreen extends StatefulWidget {
  const SantriScreen({super.key});
  @override
  State<SantriScreen> createState() => _SantriScreenState();
}

class _SantriScreenState extends State<SantriScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _filterKelas = 'Semua';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isAdmin = auth.currentUserModel?.isAdmin ?? false;
    final isGuru = auth.currentUserModel?.isGuru ?? false;
    final isWali = auth.currentUserModel?.isWaliSantri ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        title: const Text('Data Santri'),
        actions: [
          if (isAdmin)
            IconButton(icon: const Icon(Icons.person_add), onPressed: () => _showForm(context, null, auth)),
        ],
      ),
      body: Column(children: [
        Container(color: const Color(0xFF1B5E20), padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Column(children: [
          SearchTextField(controller: _searchCtrl, hint: 'Cari nama atau NIS santri...', onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 8),
          if (!isWali) SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
            'Semua', ...SantriModel.kelasList
          ].map((k) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
            label: Text(k, style: GoogleFonts.poppins(fontSize: 12, color: _filterKelas == k ? Colors.white : Colors.white70)),
            selected: _filterKelas == k,
            onSelected: (_) => setState(() => _filterKelas = k),
            selectedColor: const Color(0xFFD4A017),
            backgroundColor: Colors.white.withOpacity(0.15),
          ))).toList())),
        ])),
        Expanded(child: StreamBuilder<List<SantriModel>>(
          stream: isWali
            ? SantriService.streamSantriByWali(auth.currentUser!.uid)
            : _filterKelas == 'Semua'
              ? SantriService.streamSemuaSantri()
              : SantriService.streamSantriByKelas(_filterKelas),
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (!snap.hasData || snap.data!.isEmpty) return _emptyState();
            var list = snap.data!;
            if (_search.isNotEmpty) list = list.where((s) => s.nama.toLowerCase().contains(_search.toLowerCase()) || s.nis.contains(_search)).toList();
            if (list.isEmpty) return _emptyState(msg: 'Tidak ada santri yang ditemukan');
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (_, i) => _santriCard(list[i], isAdmin, isGuru, auth),
            );
          },
        )),
      ]),
    );
  }

  Widget _santriCard(SantriModel s, bool isAdmin, bool isGuru, AuthService auth) {
    final statusColor = {
      'aktif': Colors.blue, 'lulus': Colors.green, 'tidak_lulus': Colors.red, 'keluar': Colors.grey
    }[s.statusKelulusan] ?? Colors.grey;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(radius: 24, backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1),
          child: Text(s.nama.isNotEmpty ? s.nama[0].toUpperCase() : '?', style: GoogleFonts.poppins(color: const Color(0xFF1B5E20), fontWeight: FontWeight.bold, fontSize: 18))),
        title: Text(s.nama, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('NIS: ${s.nis} • Kelas: ${s.kelas}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(s.statusKelulusan.toUpperCase(), style: GoogleFonts.poppins(fontSize: 10, color: statusColor, fontWeight: FontWeight.w600))),
            const SizedBox(width: 8),
            Text(s.jenisKelamin == 'L' ? '♂ Laki-laki' : '♀ Perempuan', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
          ]),
        ]),
        trailing: (isAdmin || isGuru) ? PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.grey),
          onSelected: (v) {
            if (v == 'edit') _showForm(context, s, auth);
            if (v == 'delete') _confirmDelete(s.id);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')])),
            if (isAdmin) const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Hapus', style: TextStyle(color: Colors.red))])),
          ],
        ) : null,
      ),
    );
  }

  Widget _emptyState({String msg = 'Belum ada data santri'}) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
      const SizedBox(height: 16),
      Text(msg, style: GoogleFonts.poppins(color: Colors.grey.shade500)),
    ]));
  }

  void _confirmDelete(String id) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Hapus Santri'),
      content: const Text('Data santri akan dihapus permanen. Lanjutkan?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () { Navigator.pop(context); SantriService.deleteSantri(id); },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Hapus')),
      ],
    ));
  }

  void _showForm(BuildContext context, SantriModel? santri, AuthService auth) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SantriFormBottomSheet(santri: santri, auth: auth),
    );
  }
}

class SantriFormBottomSheet extends StatefulWidget {
  final SantriModel? santri;
  final AuthService auth;
  const SantriFormBottomSheet({super.key, this.santri, required this.auth});
  @override
  State<SantriFormBottomSheet> createState() => _SantriFormBottomSheetState();
}

class _SantriFormBottomSheetState extends State<SantriFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nisCtrl, _namaCtrl, _tempatCtrl, _alamatCtrl, _waliCtrl, _hpCtrl;
  String _jk = 'L';
  String _kelas = '1A';
  DateTime _tglLahir = DateTime(2005);
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final s = widget.santri;
    _nisCtrl = TextEditingController(text: s?.nis ?? '');
    _namaCtrl = TextEditingController(text: s?.nama ?? '');
    _tempatCtrl = TextEditingController(text: s?.tempatLahir ?? '');
    _alamatCtrl = TextEditingController(text: s?.alamat ?? '');
    _waliCtrl = TextEditingController(text: s?.namaWali ?? '');
    _hpCtrl = TextEditingController(text: s?.noTeleponWali ?? '');
    if (s != null) { _jk = s.jenisKelamin; _kelas = s.kelas; _tglLahir = s.tanggalLahir; }
  }

  @override
  void dispose() {
    for (final c in [_nisCtrl, _namaCtrl, _tempatCtrl, _alamatCtrl, _waliCtrl, _hpCtrl]) c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final now = DateTime.now();
      if (widget.santri == null) {
        final s = SantriModel(id: '', nis: _nisCtrl.text, nama: _namaCtrl.text, jenisKelamin: _jk, tempatLahir: _tempatCtrl.text, tanggalLahir: _tglLahir, alamat: _alamatCtrl.text, namaWali: _waliCtrl.text, noTeleponWali: _hpCtrl.text, kelas: _kelas, angkatan: '${now.year}', createdAt: now, updatedAt: now);
        await SantriService.tambahSantri(s);
      } else {
        await SantriService.updateSantri(widget.santri!.id, {'nis': _nisCtrl.text, 'nama': _namaCtrl.text, 'jenis_kelamin': _jk, 'tempat_lahir': _tempatCtrl.text, 'alamat': _alamatCtrl.text, 'nama_wali': _waliCtrl.text, 'no_telepon_wali': _hpCtrl.text, 'kelas': _kelas});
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
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(widget.santri == null ? 'Tambah Santri' : 'Edit Santri',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          CustomTextField(controller: _nisCtrl, label: 'NIS', prefixIcon: Icons.badge_outlined, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 12),
          CustomTextField(controller: _namaCtrl, label: 'Nama Lengkap', prefixIcon: Icons.person_outline, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Jenis Kelamin', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
              Row(children: [
                Expanded(child: RadioListTile<String>(title: const Text('L', style: TextStyle(fontSize: 13)), value: 'L', groupValue: _jk, onChanged: (v) => setState(() => _jk = v!), contentPadding: EdgeInsets.zero)),
                Expanded(child: RadioListTile<String>(title: const Text('P', style: TextStyle(fontSize: 13)), value: 'P', groupValue: _jk, onChanged: (v) => setState(() => _jk = v!), contentPadding: EdgeInsets.zero)),
              ]),
            ])),
            const SizedBox(width: 12),
            Expanded(child: CustomDropdownField<String>(value: _kelas, label: 'Kelas', prefixIcon: Icons.class_,
              items: SantriModel.kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
              onChanged: (v) => setState(() => _kelas = v!))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: CustomTextField(controller: _tempatCtrl, label: 'Tempat Lahir', prefixIcon: Icons.location_city_outlined)),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _tglLahir, firstDate: DateTime(1990), lastDate: DateTime.now());
              if (d != null) setState(() => _tglLahir = d);
            }, child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
              child: Row(children: [const Icon(Icons.calendar_today, size: 18, color: Colors.grey), const SizedBox(width: 8), Text(DateFormat('dd/MM/yyyy').format(_tglLahir), style: const TextStyle(fontSize: 13))])))),
          ]),
          const SizedBox(height: 12),
          CustomTextField(controller: _alamatCtrl, label: 'Alamat', prefixIcon: Icons.home_outlined, maxLines: 2),
          const SizedBox(height: 12),
          CustomTextField(controller: _waliCtrl, label: 'Nama Wali', prefixIcon: Icons.person_pin_outlined),
          const SizedBox(height: 12),
          CustomTextField(controller: _hpCtrl, label: 'No. HP Wali', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50,
            child: _loading ? const Center(child: CircularProgressIndicator()) :
              ElevatedButton(onPressed: _save, child: Text(widget.santri == null ? 'Simpan Santri' : 'Update Santri',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
          const SizedBox(height: 8),
        ]))),
      ),
    );
  }
}
