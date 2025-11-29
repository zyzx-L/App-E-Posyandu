import 'package:flutter/material.dart';
import 'package:myapp/features/settings/controllers/settings_controller.dart';
import 'package:myapp/features/profile/pages/edit_profile_page.dart';
import 'package:myapp/features/settings/pages/laporan_masalah_page.dart';
import 'package:myapp/features/auth/pages/role_page.dart'; // Asumsi halaman pilihan role

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsController _controller = SettingsController();

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  void _handleLogout() async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Konfirmasi Logout'),
            content:
                const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal')),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Logout',
                      style: TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      try {
        await _controller.logout();
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const RoleSelectionPage()), 
            (Route<dynamic> route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Logout gagal: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Kategori AKUN
            _buildSectionCard(
              title: 'Pengaturan Akun',
              children: [
                _buildSettingsTile(
                  icon: Icons.person,
                  title: 'Edit Profil',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const EditProfilePage()));
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.lock,
                  title: 'Ubah Password',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Simulasi: Navigasi ke Ubah Password')),
                    );
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.repeat,
                  title: 'Ganti Role (Bidan/Orang Tua)',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const RoleSelectionPage()));
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Kategori APLIKASI
            _buildSectionCard(
              title: 'Pengaturan Aplikasi',
              children: [
                _buildSettingsTile(
                  icon: Icons.notifications,
                  title: 'Pengaturan Notifikasi',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Simulasi: Navigasi ke Pengaturan Notifikasi')),
                    );
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.report_problem,
                  title: 'Lapor Masalah',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LaporMasalahPage()));
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.info,
                  title: 'Tentang E-Posyandu',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Simulasi: Menampilkan Informasi Aplikasi')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Tombol Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red)),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 18, color: Colors.red),
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              onTap: _handleLogout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const Divider(height: 15, thickness: 0.5),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: _primaryColor),
      title: Text(title),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
    );
  }
}
