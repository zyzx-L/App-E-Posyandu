import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // TAMBAHKAN INI!
import 'package:myapp/features/bidan/controllers/bidan_controller.dart';
import 'package:myapp/features/bidan/models/bidan_model_page.dart';
import 'package:myapp/features/auth/pages/welcome_page.dart';

class ProfileBidanPage extends StatefulWidget {
  const ProfileBidanPage({super.key});

  @override
  State<ProfileBidanPage> createState() => _ProfileBidanPageState();
}

class _ProfileBidanPageState extends State<ProfileBidanPage> {
  final ProfileBidanController _controller = ProfileBidanController();
  late Future<BidanModel> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _controller.getProfileBidan();
  }

  void _refreshProfile() {
    setState(() {
      _profileFuture = _controller.getProfileBidan();
    });
  }

  // INI YANG BENAR — LOGOUT TANPA ERROR!
  Future<void> _handleLogout() async {
    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomePage()),
      (route) => false,
    );
  }

  // Fungsi untuk menampilkan dialog edit profil
  Future<void> _showEditProfileDialog(BidanModel currentProfile) async {
    final namaController =
        TextEditingController(text: currentProfile.namaLengkap);
    final noBidanController =
        TextEditingController(text: currentProfile.nomorBidan);
    final posyanduController =
        TextEditingController(text: currentProfile.posyanduTerdaftar);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profil Bidan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: namaController,
                    decoration:
                        const InputDecoration(labelText: 'Nama Lengkap')),
                TextField(
                    controller: noBidanController,
                    decoration:
                        const InputDecoration(labelText: 'Nomor Bidan')),
                TextField(
                    controller: posyanduController,
                    decoration:
                        const InputDecoration(labelText: 'Posyandu Terdaftar')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final updatedProfile = BidanModel(
                  userId: currentProfile.userId,
                  email: currentProfile.email,
                  namaLengkap: namaController.text,
                  nomorBidan: noBidanController.text,
                  posyanduTerdaftar: posyanduController.text,
                );

                try {
                  await _controller.updateProfileBidan(updatedProfile);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Profil berhasil diperbarui!')));
                    _refreshProfile();
                    Navigator.of(context).pop();
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal memperbarui: $e')));
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Saya'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<BidanModel>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final profile = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildProfileHeader(context, profile),
                const SizedBox(height: 20),
                _buildBidanInfoSection(profile),
                const SizedBox(height: 30),
                _buildAccountMenu(context),
              ],
            ),
          );
        },
      ),
    );
  }

  // Semua widget di bawah ini tetap sama seperti kode kamu
  Widget _buildProfileHeader(BuildContext context, BidanModel profile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFC7E6FF),
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundImage: profile.fotoUrl != null
                    ? NetworkImage(profile.fotoUrl!)
                    : null,
                child: profile.fotoUrl == null
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hai, ${profile.namaLengkap}!',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildProfileButton(
                          label: 'Edit Profile?',
                          onTap: () => _showEditProfileDialog(profile),
                          icon: Icons.edit,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileButton(
      {required String label,
      required VoidCallback onTap,
      required IconData icon}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF027AB4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 5),
              Text(label,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBidanInfoSection(BidanModel profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Informasi Bidan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoCard(
                  label: 'Nomor Bidan:',
                  value: profile.nomorBidan ?? 'Belum Diisi',
                  icon: Icons.badge),
              _buildInfoCard(
                  label: 'Posyandu:',
                  value: profile.posyanduTerdaftar ?? 'Tidak Ada',
                  icon: Icons.local_hospital),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
      {required String label, required String value, required IconData icon}) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              Icon(icon, size: 30, color: const Color(0xFF027AB4)),
              const SizedBox(height: 5),
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountMenu(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Akun',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildMenuItem(Icons.notifications, 'Notifications', () {}),
          _buildMenuItem(Icons.chat, 'Pesan dan Diskusi', () {}),
          _buildMenuItem(Icons.report_problem, 'Lapor Masalah', () {}),
          _buildMenuItem(Icons.settings, 'Pengaturan', () {}),
          _buildMenuItem(Icons.info, 'Tentang E-Posyandu', () {}),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Logout', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF027AB4)),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
