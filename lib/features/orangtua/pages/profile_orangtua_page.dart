import 'package:flutter/material.dart';
import 'package:myapp/features/orangtua/controllers/profile_orangtua_controller.dart';
import 'package:myapp/features/auth/pages/login_page.dart'; // Navigasi Logout
import 'package:myapp/features/anak/pages/kms_page.dart'; // Navigasi KMS
import 'package:myapp/features/anak/pages/jadwal_imunisasi_page.dart';
import 'package:myapp/core/supabase_client.dart';

class ProfileOrangTuaPage extends StatefulWidget {
  const ProfileOrangTuaPage({super.key});

  @override
  State<ProfileOrangTuaPage> createState() => _ProfileOrangTuaPageState();
}

class _ProfileOrangTuaPageState extends State<ProfileOrangTuaPage> {
  final ProfileOrangTuaController _controller = ProfileOrangTuaController();
  late Future<Map<String, dynamic>?> _summaryFuture;

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  @override
  void initState() {
    super.initState();
    _summaryFuture = _controller.getChildSummary();
  }

  void _handleLogout() async {
    await supabase.auth.signOut();

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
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
        title:
            const Text('profile saya', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: _backgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {
              // TODO: Aksi tambahan
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final summary = snapshot.data;
            final parentName = _controller.getParentName();
            final childName = summary?['childName'] ?? 'Anak Belum Terdaftar';
            final ageInMonths = summary?['ageInMonths'] ?? 'N/A';
            final lastWeight = summary?['lastWeight'] ?? 'N/A';
            final statusGizi = summary?['statusGizi'] ?? 'N/A';

            return Column(
              children: [
                _buildProfileHeader(parentName, childName, ageInMonths),
                const SizedBox(height: 20),
                _buildStatusSection(childName, lastWeight, statusGizi),
                const SizedBox(height: 30),
                _buildAccountMenu(),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildProfileHeader(
      String parentName, String childName, dynamic ageInMonths) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hai, $parentName',
                        style:
                            const TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 5),
                    Text(
                      childName,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text('$ageInMonths bulan',
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey)),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Simulasi Edit Profile Orang Tua')),
                    );
                  },
                  child: const Text('Edit Profile?',
                      style: TextStyle(color: _primaryColor)),
                ),
              ],
            ),
          ),
          Positioned(
            top: -40,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _backgroundColor,
              ),
              child: const CircleAvatar(
                radius: 35,
                child: Icon(Icons.person, size: 40),
              ),
            ),
          ),
          Positioned(
            top: 15,
            right: 20,
            child: Row(
              children: [
                _buildTabButton('Status', isSelected: true, onTap: () {}),
                _buildTabButton('Kunjungan', isSelected: false, onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Buka Riwayat Kunjungan Anak')),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label,
      {required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? _primaryColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection(
      String childName, dynamic lastWeight, dynamic statusGizi) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: Text('Status Balita [$childName]',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Row(
            children: [
              _buildStatusItem(
                  'Berat Badan:', lastWeight.toString(), Icons.scale, () {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const KMSPage()));
              }),
              _buildStatusItem('Status Gizi:', statusGizi.toString(),
                  Icons.emoji_emotions_outlined, () {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const KMSPage()));
              }),
              _buildStatusItem('Riwayat Imunisasi:', 'Lihat Kartu KMS (online)',
                  Icons.calendar_today, () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const JadwalImunisasiPage()));
              }, isFullText: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
      String label, String value, IconData icon, VoidCallback onTap,
      {bool isFullText = false}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            padding: const EdgeInsets.all(10),
            height: isFullText ? 80 : 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: _primaryColor),
                const SizedBox(height: 2),
                Text(label,
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
                if (!isFullText)
                  Text(value,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold)),
                if (isFullText)
                  Text(value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountMenu() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          _buildMenuTile(Icons.notifications, 'Notifications', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buka Halaman Notifikasi')),
            );
          }),
          _buildMenuTile(Icons.chat_bubble_outline, 'Pesan dan Diskusi', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buka Halaman Pesan/Diskusi')),
            );
          }),
          _buildMenuTile(Icons.report_problem_outlined, 'Lapor Masalah', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buka Halaman Lapor Masalah')),
            );
          }),
          _buildMenuTile(Icons.settings, 'Pengaturan', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buka Halaman Pengaturan')),
            );
          }),
          _buildMenuTile(Icons.favorite_border, 'Tentang E-Posyandu', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buka Halaman Tentang Aplikasi')),
            );
          }),
          const SizedBox(height: 10),
          _buildMenuTile(Icons.logout, 'Logout', _handleLogout, isLogout: true),
        ],
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap,
      {bool isLogout = false}) {
    Color color = isLogout ? Colors.red : Colors.black87;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: isLogout ? Colors.red : _primaryColor),
        title: Text(title,
            style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        trailing: isLogout
            ? null
            : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(context, Icons.home, 'Beranda', onTap: () {}),
          _buildNavItem(context, Icons.insert_chart, 'KMS & Data',
              onTap: () {}),
          _buildChatButton(context),
          _buildNavItem(context, Icons.calendar_today, 'Jadwal', onTap: () {}),
          _buildNavItem(context, Icons.person, 'Pengguna',
              isSelected: true, onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label,
      {bool isSelected = false, required VoidCallback onTap}) {
    Color color = isSelected ? _primaryColor : Colors.grey;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          Text(label, style: TextStyle(color: color, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildChatButton(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _primaryColor,
        boxShadow: [
          BoxShadow(color: _primaryColor.withOpacity(0.5), blurRadius: 10)
        ],
      ),
      child: IconButton(
        icon: const Icon(Icons.chat_bubble, color: Colors.white),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Buka Halaman Konsultasi')),
          );
        },
      ),
    );
  }
}
