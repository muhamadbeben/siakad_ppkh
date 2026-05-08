import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../widgets/custom_textfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(duration: const Duration(milliseconds: 900), vsync: this);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthService>(context, listen: false);
    final ok = await auth.signIn(_emailCtrl.text, _passCtrl.text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMessage ?? 'Login gagal'),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  void _showReset() {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Reset Password'),
      content: CustomTextField(controller: ctrl, label: 'Email', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        ElevatedButton(onPressed: () async {
          final auth = Provider.of<AuthService>(context, listen: false);
          final ok = await auth.resetPassword(ctrl.text);
          if (mounted) { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Email reset terkirim!' : 'Gagal'), backgroundColor: ok ? Colors.green : Colors.red, behavior: SnackBarBehavior.floating)); }
        }, child: const Text('Kirim')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      body: Stack(children: [
        Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)]))),
        Positioned(bottom: 0, left: 0, right: 0, child: Container(
          height: MediaQuery.of(context).size.height * 0.62,
          decoration: const BoxDecoration(color: Color(0xFFF8F6F0), borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        )),
        SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 28), child: FadeTransition(opacity: _fadeAnim, child: SlideTransition(position: _slideAnim, child: Column(children: [
          const SizedBox(height: 40),
          Container(width: 88, height: 88,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))]),
            child: const Icon(Icons.school, size: 48, color: Color(0xFF1B5E20))),
          const SizedBox(height: 16),
          Text('Khoirul Huda', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Sistem Prediksi Kelulusan Santri', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 4))]),
            child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Masuk', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
              const SizedBox(height: 4),
              Text('Silakan login untuk melanjutkan', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500)),
              const SizedBox(height: 24),
              CustomTextField(controller: _emailCtrl, label: 'Email', hint: 'Masukkan email Anda', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next,
                validator: (v) { if (v == null || v.isEmpty) return 'Email wajib diisi'; if (!v.contains('@')) return 'Format email tidak valid'; return null; }),
              const SizedBox(height: 16),
              CustomTextField(controller: _passCtrl, label: 'Password', prefixIcon: Icons.lock_outline, obscureText: _obscure, textInputAction: TextInputAction.done, onSubmitted: (_) => _login(),
                suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.grey, size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
                validator: (v) { if (v == null || v.isEmpty) return 'Password wajib diisi'; if (v.length < 6) return 'Minimal 6 karakter'; return null; }),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _showReset, child: Text('Lupa Password?', style: GoogleFonts.poppins(color: const Color(0xFF1B5E20), fontSize: 13, fontWeight: FontWeight.w500)))),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, height: 52,
                child: auth.isLoading ? const Center(child: CircularProgressIndicator()) : ElevatedButton(onPressed: _login,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: Text('MASUK', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1)))),
            ])),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.2))),
            child: Column(children: [
              Text('Akses berdasarkan peran:', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _roleChip(Icons.admin_panel_settings, 'Admin'),
                _roleChip(Icons.person, 'Guru'),
                _roleChip(Icons.family_restroom, 'Wali Santri'),
              ]),
            ]),
          ),
          const SizedBox(height: 32),
        ]))))),
      ]),
    );
  }

  Widget _roleChip(IconData icon, String label) {
    return Column(children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: Icon(icon, color: Colors.white, size: 20)),
      const SizedBox(height: 4),
      Text(label, style: GoogleFonts.poppins(color: Colors.white, fontSize: 11)),
    ]);
  }
}
