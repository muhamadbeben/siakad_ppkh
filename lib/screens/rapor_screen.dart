import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/rapor_service.dart';
import '../services/santri_service.dart';
import '../models/rapor_model.dart';
import '../models/santri_model.dart';
import '../services/rapor_pdf_service.dart';
import '../widgets/custom_textfield.dart';

class RaporScreen extends StatefulWidget {
  const RaporScreen({super.key});
  @override
  State<RaporScreen> createState() => _RaporScreenState();
}

class _RaporScreenState extends State<RaporScreen> {
  String _filterKelas = 'Semua';
  String _filterSemester = '1';
  String _tahunAjaran = '2024/2025';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isWali = auth.currentUserModel?.isWaliSantri ?? false;
    final isAdmin = auth.currentUserModel?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        title: const Text('Rapor Santri'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onSelected: (v) {
              if (v.startsWith('sem:')) setState(() => _filterSemester = v.substring(4));
              else if (v.startsWith('ta:')) setState(() => _tahunAjaran = v.substring(3));
              else setState(() => _filterKelas = v);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(enabled: false, child: Text('Kelas', style: TextStyle(fontWeight: FontWeight.bold))),
              ...['Semua', ...SantriModel.kelasList].map((k) => PopupMenuItem(value: k, child: Text(k))),
              const PopupMenuItem(enabled: false, child: Text('Semester', style: TextStyle(fontWeight: FontWeight.bold))),
              const PopupMenuItem(value: 'sem:1', child: Text('Semester 1')),
              const PopupMenuItem(value: 'sem:2', child: Text('Semester 2')),
              const PopupMenuItem(enabled: false, child: Text('Tahun Ajaran', style: TextStyle(fontWeight: FontWeight.bold))),
              ...['ta:2024/2025', 'ta:2023/2024'].map((t) => PopupMenuItem(value: t, child: Text(t.substring(3)))),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            const Icon(Icons.filter_alt, size: 16, color: Color(0xFF1B5E20)),
            const SizedBox(width: 8),
            Text('Kelas: ${_filterKelas} | Sem: ${_filterSemester} | TA: ${_tahunAjaran}',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700)),
          ])),
        Expanded(child: isWali ? _waliRaporView(auth) : _adminRaporView(isAdmin)),
      ]),
      floatingActionButton: isAdmin ? FloatingActionButton.extended(
        onPressed: () => _showGenerateRapor(context),
        backgroundColor: const Color(0xFF1B5E20),
        icon: const Icon(Icons.add), label: Text('Generate Rapor', style: GoogleFonts.poppins()),
      ) : null,
    );
  }

  Widget _waliRaporView(AuthService auth) {
    return StreamBuilder<List<SantriModel>>(
      stream: SantriService.streamSantriByWali(auth.currentUser!.uid),
      builder: (ctx, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.data!.isEmpty) return Center(child: Text('Tidak ada santri terhubung', style: GoogleFonts.poppins(color: Colors.grey)));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.length,
          itemBuilder: (_, i) {
            final santri = snap.data![i];
            return StreamBuilder<List<RaporModel>>(
              stream: RaporService.streamRaporBySantri(santri.id),
              builder: (ctx2, rSnap) {
                final raporList = rSnap.data ?? [];
                return _santriRaporCard(santri, raporList, false);
              },
            );
          },
        );
      },
    );
  }

  Widget _adminRaporView(bool isAdmin) {
    return StreamBuilder<List<RaporModel>>(
      stream: _filterKelas == 'Semua'
        ? null
        : RaporService.streamRaporByKelas(kelas: _filterKelas, semester: _filterSemester, tahunAjaran: _tahunAjaran),
      builder: (ctx, snap) {
        if (_filterKelas == 'Semua') {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.filter_alt, size: 64, color: Color(0xFF1B5E20)),
            const SizedBox(height: 16),
            Text('Pilih kelas untuk melihat rapor', style: GoogleFonts.poppins(color: Colors.grey)),
          ]));
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final list = snap.data!;
        if (list.isEmpty) return Center(child: Text('Belum ada rapor untuk kelas $_filterKelas', style: GoogleFonts.poppins(color: Colors.grey)));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) => _raporCard(list[i], isAdmin),
        );
      },
    );
  }

  Widget _santriRaporCard(SantriModel santri, List<RaporModel> raporList, bool isAdmin) {
    return Container(margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1),
          child: Text(santri.nama[0], style: GoogleFonts.poppins(color: const Color(0xFF1B5E20), fontWeight: FontWeight.bold))),
        title: Text(santri.nama, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('${raporList.length} rapor tersedia', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
        children: raporList.isEmpty
          ? [Padding(padding: const EdgeInsets.all(16), child: Text('Belum ada rapor', style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)))]
          : raporList.map((r) => _raporCard(r, isAdmin)).toList(),
      ),
    );
  }

  Widget _raporCard(RaporModel rapor, bool isAdmin) {
    final statusColor = {'naik': Colors.green, 'lulus': Colors.green, 'tidak_naik': Colors.red, 'tidak_lulus': Colors.red}[rapor.statusKenaikan] ?? Colors.grey;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border(left: BorderSide(color: statusColor, width: 4)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Column(children: [
        ListTile(
          title: Text(rapor.santriNama, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
          subtitle: Text('NIS: ${rapor.nis} | Kelas: ${rapor.kelas} | Sem ${rapor.semester} | ${rapor.tahunAjaran}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF1B5E20)), onPressed: () => RaporPdfService.cetakRapor(rapor)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(rapor.statusKenaikan.toUpperCase().replaceAll('_', ' '), style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor))),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _raporStat('Rata-rata', rapor.rataRata.toStringAsFixed(1), Colors.blue),
          _raporStat('Peringkat', '#${rapor.peringkat}', Colors.orange),
          _raporStat('Kehadiran', '${rapor.persentaseKehadiran.toStringAsFixed(0)}%', Colors.green),
          _raporStat('Mapel', '${rapor.nilaiPerMapel.length}', Colors.purple),
        ])),
      ]),
    );
  }

  Widget _raporStat(String label, String value, Color color) {
    return Column(children: [
      Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
    ]);
  }

  void _showGenerateRapor(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(padding: const EdgeInsets.all(24), height: 300,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Generate Rapor', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('Fitur generate rapor otomatis dari data nilai. Pilih kelas dan semester untuk generate rapor semua santri sekaligus.', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
            const Spacer(),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))),
          ])),
      ),
    );
  }
}
