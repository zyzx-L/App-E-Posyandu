import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/features/anak/controllers/jadwal_controller.dart';
import 'package:myapp/features/anak/models/anak_model.dart';
import 'package:myapp/features/anak/models/imunisasi_model_page.dart';
import 'package:intl/intl.dart';

class JadwalImunisasiPage extends StatefulWidget {
  const JadwalImunisasiPage({super.key});

  @override
  State<JadwalImunisasiPage> createState() => _JadwalImunisasiPageState();
}

class _JadwalImunisasiPageState extends State<JadwalImunisasiPage> {
  final JadwalController _controller = JadwalController();
  late Future<AnakModel?> _childDetailFuture;

  static const Color _primary = Color(0xFF027AB4);
  static const Color _bg = Color(0xFFC7E6FF);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    _childDetailFuture = userId != null
        ? _controller.getChildDetail(userId)
        : Future.value(null);
    setState(() {});
  }

  int _calculateAgeInMonths(DateTime birthDate, DateTime targetDate) {
    int years = targetDate.year - birthDate.year;
    int months = targetDate.month - birthDate.month;
    if (targetDate.day < birthDate.day) months--;
    if (months < 0) months += 12;
    return years * 12 + months;
  }

  Map<int, List<ImunisasiModel>> _groupByAge(
      List<ImunisasiModel> records, DateTime birthDate) {
    final Map<int, List<ImunisasiModel>> grouped = {};

    for (final record in records) {
      final ageInMonths =
          _calculateAgeInMonths(birthDate, record.scheduleDate);
      grouped.putIfAbsent(ageInMonths, () => []).add(record);
    }

    final sortedKeys = grouped.keys.toList()..sort();
    return {for (final key in sortedKeys) key: grouped[key]!};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text(
          'Jadwal Imunisasi Anak',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: _bg,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: FutureBuilder<AnakModel?>(
          future: _childDetailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError ||
                snapshot.data == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    snapshot.hasError
                        ? 'Terjadi kesalahan saat memuat data.'
                        : 'Data anak belum terdaftar.\nSilakan lengkapi profil anak terlebih dahulu.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              );
            }

            final child = snapshot.data!;

            return FutureBuilder<List<ImunisasiModel>>(
              future: _controller.getAllImunisasiRecords(child.id!),
              builder: (context, recordSnapshot) {
                if (recordSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (recordSnapshot.hasError) {
                  return Center(
                    child: Text('Error: ${recordSnapshot.error}'),
                  );
                }

                final records = recordSnapshot.data ?? [];
                final groupedRecords =
                    _groupByAge(records, child.tanggalLahir);

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 100),
                  children: [
                    const SizedBox(height: 20),
                    _buildChildHeader(child),
                    const SizedBox(height: 20),
                    if (records.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Belum ada jadwal imunisasi tercatat.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                      )
                    else
                      ...groupedRecords.entries.map((entry) {
                        final ageKey = entry.key;
                        final label = ageKey == 0
                            ? 'Usia 0–1 Bulan'
                            : 'Usia $ageKey Bulan';
                        return _buildAgeGroup(label, entry.value);
                      }),
                  ],
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildChildHeader(AnakModel child) {
    final currentAge =
        _calculateAgeInMonths(child.tanggalLahir, DateTime.now());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: _primary.withOpacity(0.15),
              child: const Icon(Icons.child_care, size: 40, color: _primary),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.namaAnak,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  '$currentAge bulan',
                  style: const TextStyle(fontSize: 15, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeGroup(String title, List<ImunisasiModel> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...items.map(_buildImunisasiCard),
        ],
      ),
    );
  }

  Widget _buildImunisasiCard(ImunisasiModel item) {
    final bool isDone = item.isCompleted ?? false;
    final String formattedDate = DateFormat('dd MMM yyyy').format(item.scheduleDate);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 3,
      color: isDone ? Colors.green.shade50 : _primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(
          isDone ? Icons.check_circle : Icons.schedule,
          size: 38,
          color: isDone ? Colors.green.shade700 : _primary,
        ),
        title: Text(
          item.imunisasiName,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15.5,
            color: isDone ? Colors.black87 : _primary,
          ),
        ),
        subtitle: isDone
            ? const Text('Sudah divaksin',
                style: TextStyle(color: Colors.green))
            : (null),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isDone ? 'Selesai' : 'Jadwal',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDone ? Colors.green.shade700 : _primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              formattedDate,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 74,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 10, offset: Offset(0, -2))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home, 'Beranda',
              () => Navigator.pushReplacementNamed(context, '/data_anak')),
          _navItem(Icons.insert_chart, 'KMS',
              () => Navigator.pushReplacementNamed(context, '/kms')),
          _chatButton(),
          _navItem(Icons.calendar_today, 'Jadwal', null, selected: true),
          _navItem(Icons.person, 'Profile',
              () => Navigator.pushReplacementNamed(context, '/profile')),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, VoidCallback? onTap,
      {bool selected = false}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: selected ? _primary : Colors.grey[600], size: 28),
          Text(
            label,
            style: TextStyle(
              color: selected ? _primary : Colors.grey[600],
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chatButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 64,
        height: 64,
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _primary,
          boxShadow: [
            BoxShadow(color: _primary.withOpacity(0.5), blurRadius: 12)
          ],
        ),
        child: const Icon(Icons.chat_bubble, color: Colors.white, size: 30),
      ),
    );
  }
}
