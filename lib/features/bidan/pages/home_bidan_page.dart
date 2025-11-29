import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/bidan/controllers/home_bidan_controller.dart';
import 'package:myapp/features/bidan/models/schedule_model_page.dart';
import 'package:myapp/features/bidan/pages/profile_bidan_page.dart';
import 'package:intl/intl.dart';

class HomeBidanPage extends StatefulWidget {
  const HomeBidanPage({super.key});

  @override
  State<HomeBidanPage> createState() => _HomeBidanPageState();
}

class _HomeBidanPageState extends State<HomeBidanPage> {
  final HomeBidanController _controller = HomeBidanController();
  final supabase = Supabase.instance.client;

  late Future<Map<String, int>> _summaryFuture;
  late Future<List<ScheduleModel>> _scheduleFuture;

  // Warna Utama
  static const Color primaryColor = Color(0xFF027AB4);
  static const Color backgroundColor = Color(0xFFC7E6FF);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _summaryFuture = _controller.getSummaryToday();
      _scheduleFuture = _controller.getUpcomingSchedules();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final bidanName = user?.userMetadata?['full_name'] ??
        user?.userMetadata?['username'] ??
        user?.email?.split('@').first ??
        'Bidan';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        color: primaryColor,
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.only(
                    top: 60, left: 20, right: 20, bottom: 30),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.favorite,
                                  color: Colors.green, size: 28),
                              SizedBox(width: 8),
                              Text('E-Posyandu',
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text('Selamat datang kembali,',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.black54)),
                          Text(bidanName,
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProfileBidanPage())),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: primaryColor.withOpacity(0.2),
                        child: const Icon(Icons.person,
                            size: 36, color: primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Ringkasan Hari Ini
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: FutureBuilder<Map<String, int>>(
                  future: _summaryFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildLoadingCard();
                    }
                    if (snapshot.hasError) {
                      return _buildErrorCard();
                    }

                    final data = snapshot.data ??
                        {'totalKunjungan': 0, 'imunisasiTerjadwal': 0};
                    return _buildSummaryCard(
                        data['totalKunjungan']!, data['imunisasiTerjadwal']!);
                  },
                ),
              ),
            ),

            // Judul Jadwal
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Jadwal Praktik Mendatang',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryColor)),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // List Jadwal
            _buildScheduleList(),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator(color: primaryColor)),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      color: Colors.red[50],
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Gagal memuat data hari ini',
            style: TextStyle(color: Colors.red)),
      ),
    );
  }

  Widget _buildSummaryCard(int kunjungan, int imunisasi) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20), color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ringkasan Hari Ini',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryItem(
                    'Kunjungan', kunjungan.toString(), Icons.people_alt),
                _summaryItem('Imunisasi', imunisasi.toString(), Icons.vaccines),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 44, color: primaryColor),
        const SizedBox(height: 12),
        Text(value,
            style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: primaryColor)),
        Text(label,
            style: const TextStyle(fontSize: 14, color: Colors.black54)),
      ],
    );
  }

  Widget _buildScheduleList() {
    return FutureBuilder<List<ScheduleModel>>(
      future: _scheduleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
              child: Center(
                  child: CircularProgressIndicator(color: primaryColor)));
        }
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
              child: Center(child: Text('Error: ${snapshot.error}')));
        }

        final schedules = snapshot.data ?? [];
        if (schedules.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Text('Belum ada jadwal hari ini',
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildScheduleCard(schedules[index]),
            childCount: schedules.length,
          ),
        );
      },
    );
  }

  Widget _buildScheduleCard(ScheduleModel schedule) {
    final dateFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');
    final timeFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: primaryColor.withOpacity(0.1),
          child: const Icon(Icons.child_care, color: primaryColor),
        ),
        title: Text(schedule.childName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.calendar_today, size: 16),
              const SizedBox(width: 6),
              Text(dateFormat.format(schedule.appointmentTime))
            ]),
            Row(children: [
              const Icon(Icons.access_time, size: 16),
              const SizedBox(width: 6),
              Text('Pukul ${timeFormat.format(schedule.appointmentTime)} WIB')
            ]),
            if (schedule.notes.isNotEmpty)
              Text(schedule.notes,
                  style: const TextStyle(
                      color: Colors.grey, fontStyle: FontStyle.italic)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Detail: ${schedule.childName}')));
        },
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_filled, 'Beranda', isActive: true),
          _navItem(Icons.bar_chart, 'Data'),
          _floatingChatButton(),
          _navItem(Icons.calendar_month, 'Jadwal'),
          _navItem(Icons.person, 'Profil'),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, {bool isActive = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isActive ? primaryColor : Colors.grey[600], size: 28),
        Text(label,
            style: TextStyle(
                color: isActive ? primaryColor : Colors.grey[600],
                fontSize: 11)),
      ],
    );
  }

  Widget _floatingChatButton() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primaryColor,
        boxShadow: [
          BoxShadow(
              color: primaryColor.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 5))
        ],
      ),
      child: IconButton(
        icon: const Icon(Icons.chat, color: Colors.white, size: 30),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitur Chat Konsultasi')));
        },
      ),
    );
  }
}
