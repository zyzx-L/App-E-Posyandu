import 'package:myapp/core/supabase_client.dart';
import 'package:flutter/material.dart';
import 'package:myapp/features/orangtua/controllers/home_orangtua_controller.dart';
import 'package:myapp/features/anak/models/anak_model.dart';
import 'package:myapp/features/anak/models/imunisasi_model_page.dart';
import 'package:myapp/features/orangtua/pages/profile_orangtua_page.dart';
import 'package:myapp/features/antrian/pages/antrian_page.dart';
import 'package:myapp/features/stok_vitamin/pages/stok_vitamin_page.dart';
import 'package:myapp/features/edukasi/pages/edukasi_page.dart';

import 'package:intl/intl.dart';

class HomeOrangTuaPage extends StatefulWidget {
  const HomeOrangTuaPage({super.key});

  @override
  State<HomeOrangTuaPage> createState() => _HomeOrangTuaPageState();
}

class _HomeOrangTuaPageState extends State<HomeOrangTuaPage> {
  final HomeOrangTuaController _controller = HomeOrangTuaController();
  late Future<AnakModel?> _childFuture;

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  @override
  void initState() {
    super.initState();
    _childFuture = _controller.getPrimaryChild();
  }

  @override
  Widget build(BuildContext context) {
    final parentName =
        supabase.auth.currentUser?.userMetadata?['username'] ?? 'Ibu/Ayah';

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverList(
            delegate: SliverChildListDelegate(
              [
                _buildHeader(parentName),
                _buildChildSummary(),
                _buildImmunizationReminder(),
                _buildQuickAccessFeatures(context),
                _buildDailyInfo(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildHeader(String parentName) {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
      color: _backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.favorite, size: 28, color: Colors.green),
                  const SizedBox(width: 5),
                  Text('E-Posyandu',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Selamat Pagi, $parentName',
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor),
              ),
            ],
          ),
          // Tombol Profil Orang Tua
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (context) => const ProfileOrangTuaPage()),
              );
            },
            child: const CircleAvatar(
              radius: 25,
              child: Icon(Icons.person, size: 30),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
      child: FutureBuilder<AnakModel?>(
        future: _childFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data == null) {
            return const Center(child: Text('Data Anak Belum Ditemukan.'));
          }

          final AnakModel child = snapshot.data!;
          final ageInMonths =
              DateTime.now().difference(child.tanggalLahir).inDays ~/ 30;

          const isImmunizationComplete = true;

          return Card(
            elevation: 5,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person_outline, size: 35),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.namaAnak,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            'Usia: $ageInMonths Bulan',
                            style: const TextStyle(
                                fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(width: 10),
                          if (isImmunizationComplete)
                            const Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: Colors.green, size: 16),
                                SizedBox(width: 5),
                                Text('Imunisasi Dasar Lengkap',
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.green)),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImmunizationReminder() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
      child: FutureBuilder<AnakModel?>(
        future: _childFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container();
          }
          if (snapshot.data == null) return Container();

          final child = snapshot.data!;
          return FutureBuilder<ImunisasiModel?>(
            future: _controller.getNextImmunizationReminder(child.id!),
            builder: (context, reminderSnapshot) {
              if (reminderSnapshot.connectionState == ConnectionState.waiting) {
                return Container();
              }

              final ImunisasiModel? reminder = reminderSnapshot.data;

              String title = 'Pengingat Imunisasi Berikutnya';
              String message;
              if (reminder != null) {
                final dateFormat = DateFormat('EEEE, dd MMMM yyyy');
                message =
                    'Anak anda, **${child.namaAnak}**, dijadwalkan imunisasi **${reminder.imunisasiName}** pada **${dateFormat.format(reminder.scheduleDate)}** di Posyandu **${child.posyanduTerdaftar}**. ';
              } else {
                message =
                    'Tidak ada imunisasi terjadwal dalam waktu dekat atau semua sudah selesai.';
              }

              return Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.amber, width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.amber.withOpacity(0.2), blurRadius: 5)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange)),
                    const SizedBox(height: 10),
                    Text(message.replaceAll('**', ''),
                        style: const TextStyle(fontSize: 14)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildQuickAccessFeatures(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildFeatureButton(
            context,
            Icons.queue,
            'Layanan antrian',
            const AntrianPage(),
          ),
          _buildFeatureButton(
            context,
            Icons.local_hospital,
            'Ketersediaan obat/vitamin',
            const StokVitaminPage(),
          ),
          _buildFeatureButton(
            context,
            Icons.menu_book,
            'Edukasi Kesehatan',
            const EdukasiPage(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureButton(
      BuildContext context, IconData icon, String label, Widget targetPage) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => targetPage),
            );
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: _primaryColor, width: 1),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)
              ],
            ),
            child: Icon(icon, size: 40, color: _primaryColor),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 80,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline,
                  size: 50, color: Colors.amber),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Info Hari ini: Tips MPASI untuk usia 6 Bulan',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Membuka detail tips MPASI')),
                        );
                      },
                      child: const Text('Baca Selengkapnya',
                          style: TextStyle(
                              color: _primaryColor,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
          _buildNavItem(context, Icons.home, 'Beranda',
              isSelected: true, onTap: () {}),
          _buildNavItem(context, Icons.insert_chart, 'KMS & Data',
              onTap: () {}),
          _buildChatButton(context),
          _buildNavItem(context, Icons.calendar_today, 'Jadwal', onTap: () {}),
          _buildNavItem(context, Icons.person, 'Pengguna', onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (context) => const ProfileOrangTuaPage()),
            );
          }),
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
