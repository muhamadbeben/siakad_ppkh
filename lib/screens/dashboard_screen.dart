import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/santri_service.dart';
import '../services/prediksi_service.dart';
import '../config/firebase_config.dart';
import 'santri_screen.dart';
import 'nilai_screen.dart';
import 'prediksi_screen.dart';
import 'rapor_screen.dart';
import 'jadwal_pelajaran_screen.dart';
import 'laporan_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> _stats = {};
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await SantriService.getStatistikSantri();
      if (mounted) setState(() { _stats = stats; _loadingStats = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingStats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUserModel;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      body: CustomScrollView(slivers: [
        _buildAppBar(auth, user.nama, user.role),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(delegate: SliverChildListDelegate([
            if (user.isAdmin || user.isGuru) ...[
              _buildStatCards(),
              const SizedBox(height: 20),
            ],
            _buildMenuGrid(user.role),
            const SizedBox(height: 20),
            if (user.isAdmin || user.isGuru) _buildRecentActivity(),
          ])),
        ),
      ]),
    );
  }

  Widget _buildAppBar(AuthService auth, String nama, String role) {
    final now = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: const Color(0xFF1B5E20),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
          ),
          child: SafeArea(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Assalamualaikum,', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(nama, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFD4A017), borderRadius: BorderRadius.circular(20)),
                    child: Text(_roleLabel(role), style: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))),
                ])),
                GestureDetector(
                  onTap: _showProfileMenu,
                  child: Container(width: 52, height: 52,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.person, color: Colors.white, size: 28)),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [const Icon(Icons.calendar_today, color: Colors.white60, size: 14), const SizedBox(width: 6), Text(now, style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12))]),
            ]),
          )),
        ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => _confirmLogout(auth)),
      ],
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case UserRole.admin: return 'Administrator';
      case UserRole.guru: return 'Guru / Ustadz';
      case UserRole.waliSantri: return 'Wali Santri';
      default: return role;
    }
  }

  Widget _buildStatCards() {
    if (_loadingStats) return const Center(child: CircularProgressIndicator());
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Statistik Santri', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
        children: [
          _statCard('Total Santri', '${_stats['total'] ?? 0}', Icons.people, const Color(0xFF1B5E20)),
          _statCard('Santri Aktif', '${_stats['aktif'] ?? 0}', Icons.how_to_reg, Colors.blue.shade700),
          _statCard('Lulus', '${_stats['lulus'] ?? 0}', Icons.school, Colors.green.shade700),
          _statCard('Tidak Lulus', '${_stats['tidak_lulus'] ?? 0}', Icons.cancel, Colors.red.shade700),
        ],
      ),
    ]);
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 24)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(value, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }

  Widget _buildMenuGrid(String role) {
    final menus = _getMenus(role);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Menu Utama', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.9),
        itemCount: menus.length,
        itemBuilder: (_, i) => _menuCard(menus[i]),
      ),
    ]);
  }

  List<Map<String, dynamic>> _getMenus(String role) {
    final all = [
      {'icon': Icons.people, 'label': 'Data\nSantri', 'color': const Color(0xFF1B5E20), 'screen': const SantriScreen(), 'roles': ['admin', 'guru', 'wali_santri']},
      {'icon': Icons.grade, 'label': 'Input\nNilai', 'color': Colors.blue.shade700, 'screen': const NilaiScreen(), 'roles': ['admin', 'guru']},
      {'icon': Icons.psychology, 'label': 'Prediksi\nKelulusan', 'color': Colors.purple.shade700, 'screen': const PrediksiScreen(), 'roles': ['admin', 'guru', 'wali_santri']},
      {'icon': Icons.receipt_long, 'label': 'Rapor\nSantri', 'color': Colors.orange.shade700, 'screen': const RaporScreen(), 'roles': ['admin', 'guru', 'wali_santri']},
      {'icon': Icons.calendar_month, 'label': 'Jadwal\nPelajaran', 'color': Colors.teal.shade700, 'screen': const JadwalPelajaranScreen(), 'roles': ['admin', 'guru', 'wali_santri']},
      {'icon': Icons.bar_chart, 'label': 'Laporan\n& Analisis', 'color': Colors.red.shade700, 'screen': const LaporanScreen(), 'roles': ['admin']},
    ];
    return all.where((m) => (m['roles'] as List).contains(role)).toList();
  }

  Widget _menuCard(Map<String, dynamic> menu) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => menu['screen'] as Widget)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: (menu['color'] as Color).withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(menu['icon'] as IconData, color: menu['color'] as Color, size: 28)),
          const SizedBox(height: 8),
          Text(menu['label'] as String, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Aktivitas Terbaru', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
      const SizedBox(height: 12),
      StreamBuilder(
        stream: PrediksiService.streamSemuaPrediksi(),
        builder: (ctx, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!.take(5).toList();
          if (list.isEmpty) return Container(padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text('Belum ada prediksi', style: GoogleFonts.poppins(color: Colors.grey))));
          return Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: ListView.separated(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (_, i) {
                final p = list[i];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: CircleAvatar(
                    backgroundColor: p.isLulus ? Colors.green.shade100 : Colors.red.shade100,
                    child: Icon(p.isLulus ? Icons.check : Icons.close, color: p.isLulus ? Colors.green.shade700 : Colors.red.shade700, size: 18)),
                  title: Text(p.santriNama, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text('${p.kelas} • ${DateFormat('d MMM yyyy').format(p.tanggalPrediksi)}',
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                  trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: p.isLulus ? Colors.green.shade100 : Colors.red.shade100, borderRadius: BorderRadius.circular(20)),
                    child: Text(p.isLulus ? 'LULUS' : 'TIDAK', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: p.isLulus ? Colors.green.shade800 : Colors.red.shade800))),
                );
              },
            ),
          );
        },
      ),
    ]);
  }

  void _showProfileMenu() {
    final auth = Provider.of<AuthService>(context, listen: false);
    showModalBottomSheet(context: context, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        CircleAvatar(radius: 36, backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1), child: const Icon(Icons.person, size: 36, color: Color(0xFF1B5E20))),
        const SizedBox(height: 12),
        Text(auth.currentUserModel?.nama ?? '', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(auth.currentUserModel?.email ?? '', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 20),
        ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: Text('Keluar', style: GoogleFonts.poppins(color: Colors.red)),
          onTap: () { Navigator.pop(context); _confirmLogout(auth); }),
      ])));
  }

  void _confirmLogout(AuthService auth) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Konfirmasi Keluar'),
      content: const Text('Apakah Anda yakin ingin keluar?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(onPressed: () { Navigator.pop(context); auth.signOut(); },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Keluar')),
      ],
    ));
  }
}