import 'package:flutter/material.dart';

import '../../services/app_store.dart';
import '../../services/auth_service.dart';
import '../../services/supabase_store.dart';
import '../../theme/app_theme.dart';
import '../login_screen.dart';

class PengaturanTokoScreen extends StatefulWidget {
  const PengaturanTokoScreen({super.key});

  @override
  State<PengaturanTokoScreen> createState() => _PengaturanTokoScreenState();
}

class _PengaturanTokoScreenState extends State<PengaturanTokoScreen> {
  late final TextEditingController _nama;
  late final TextEditingController _pemilik;
  late final TextEditingController _alamat;
  late final TextEditingController _telepon;

  @override
  void initState() {
    super.initState();
    final profil = AppStore.profilToko;
    _nama = TextEditingController(text: profil.namaToko);
    _pemilik = TextEditingController(text: profil.namaPemilik);
    _alamat = TextEditingController(text: profil.alamat);
    _telepon = TextEditingController(text: profil.noTelp);
  }

  @override
  void dispose() {
    _nama.dispose();
    _pemilik.dispose();
    _alamat.dispose();
    _telepon.dispose();
    super.dispose();
  }

  void _save() {
    if (_nama.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama toko wajib diisi')));
      return;
    }
    setState(() {
      AppStore.profilToko.namaToko = _nama.text.trim();
      AppStore.profilToko.namaPemilik = _pemilik.text.trim();
      AppStore.profilToko.alamat = _alamat.text.trim();
      AppStore.profilToko.noTelp = _telepon.text.trim();
      SupabaseStore.simpanProfil(AppStore.profilToko);
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengaturan toko berhasil disimpan')));
  }

  void _logout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun owner?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              AuthService.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pengaturan Toko')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
        child: Row(children: [Container(width: 64, height: 64, padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: AppTheme.lightBgGreen, shape: BoxShape.circle), child: ClipOval(child: Image.asset('assets/images/logo.png', fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.storefront, color: AppTheme.primaryGreen)))),
          const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_nama.text.isEmpty ? 'Nama Toko' : _nama.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 4), Text(_alamat.text, style: const TextStyle(color: AppTheme.textMuted))]))])),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
        child: Column(children: [
          TextField(controller: _nama, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Nama Toko', prefixIcon: Icon(Icons.store_outlined))),
          const SizedBox(height: 12),
          TextField(controller: _pemilik, decoration: const InputDecoration(labelText: 'Nama Pemilik', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 12),
          TextField(controller: _alamat, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Alamat', prefixIcon: Icon(Icons.location_on_outlined))),
          const SizedBox(height: 12),
          TextField(controller: _telepon, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone_outlined))),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: _save, child: const Text('Simpan Pengaturan')),
        ])),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: _logout,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text('Logout', style: TextStyle(fontSize: 16)),
      ),
    ]),
  );
}