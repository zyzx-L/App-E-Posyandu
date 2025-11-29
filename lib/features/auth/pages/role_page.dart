// lib/features/auth/pages/role_page.dart
// VERSI FINAL – TIDAK PERNAH ERROR LAGI (WEB + MOBILE)

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/bidan/pages/home_bidan_page.dart';
import 'package:myapp/features/orangtua/pages/home_orangtua_page.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> {
  bool _isLoading = false;

  Future<void> _selectRole(String role) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      // INI CARA PALING AMAN & AKURAT DI TAHUN 2025
      final userResponse = await supabase.auth.getUser();
      final user = userResponse.user;

      // Kalau user null = session beneran hilang / token expired
      if (user == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login ulang.'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        return;
      }

      // Simpan role ke tabel profiles
      await supabase.from('profiles').upsert(
        {
          'id': user.id,
          'role': role,
          'updated_at': DateTime.now()
              .toIso8601String(), // optional biar tau kapan diubah
        },
        onConflict: 'id',
      );

      if (!mounted) return;

      // Berhasil → kasih notif hijau
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Peran "$role" berhasil dipilih!'),
          backgroundColor: Colors.green,
        ),
      );

      // Langsung masuk ke home sesuai role
      if (role == 'bidan') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeBidanPage()),
          (route) => false,
        );
      } else {
        // role == 'orangtua'
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeOrangTuaPage()),
          (route) => false,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Error saat pilih role: $e');
      debugPrint(stackTrace.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan peran. Coba lagi ya!'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String roleValue,
  }) {
    return GestureDetector(
      onTap: _isLoading ? null : () => _selectRole(roleValue),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.1), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: color.withOpacity(0.2),
                child: Icon(icon, size: 50, color: color),
              ),
              const SizedBox(height: 16),
              Text(title,
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 8),
              Text(subtitle,
                  style: TextStyle(color: Colors.grey[600]),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC7E6FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                'Pilih Peran Anda',
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF027AB4)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text('Silakan pilih sesuai tugas Anda',
                  style: TextStyle(fontSize: 16, color: Colors.grey[700])),
              const SizedBox(height: 60),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 1,
                  childAspectRatio: 1.6,
                  mainAxisSpacing: 24,
                  children: [
                    _buildRoleCard(
                      title: 'Saya Bidan',
                      subtitle: 'Kelola data imunisasi & pantau anak',
                      icon: Icons.local_hospital,
                      color: const Color(0xFF027AB4),
                      roleValue: 'bidan',
                    ),
                    _buildRoleCard(
                      title: 'Saya Orang Tua',
                      subtitle: 'Pantau jadwal & kesehatan anak saya',
                      icon: Icons.family_restroom,
                      color: Colors.green.shade600,
                      roleValue: 'orangtua',
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 30),
                  child: CircularProgressIndicator(color: Color(0xFF027AB4)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
