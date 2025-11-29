import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import 'package:myapp/features/kms/controllers/kms_controller.dart';
import 'package:myapp/features/kms/models/growth_record_model.dart';
import 'package:myapp/features/anak/models/anak_model.dart';

class KMSPage extends StatefulWidget {
  const KMSPage({super.key});

  @override
  State<KMSPage> createState() => _KMSPageState();
}

class _KMSPageState extends State<KMSPage> {
  final KMSController _controller = KMSController();

  late Future<AnakModel?> _childDetailFuture = Future.value(null);
  late Future<List<GrowthRecordModel>> _growthRecordsFuture = Future.value([]);

  static const Color _primaryColor = Color(0xFF027AB4);
  String? _currentChildId;

  @override
  void initState() {
    super.initState();
    _loadKmsData();
  }

  void _loadKmsData() {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId != null) {
      _childDetailFuture = _controller.getChildDetail(userId).then((child) {
        if (child != null && child.id != null) {
          _currentChildId = child.id;
          _growthRecordsFuture = _controller.getGrowthRecords(child.id!);
        } else {
          _growthRecordsFuture = Future.value([]);
        }
        return child;
      });
    } else {
      _childDetailFuture = Future.value(null);
      _growthRecordsFuture = Future.value([]);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC7E6FF),
      appBar: AppBar(
        title: const Text(
          'KMS & Data',
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFC7E6FF),
        elevation: 0,
      ),
      body: FutureBuilder<AnakModel?>(
        future: _childDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Text(
                snapshot.hasError
                    ? 'Error: ${snapshot.error}'
                    : 'Data Anak Belum Terdaftar.',
              ),
            );
          }

          final child = snapshot.data!;
          final ageInMonths =
              DateTime.now().difference(child.tanggalLahir).inDays ~/ 30;

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildChildHeader(child, ageInMonths),
                const SizedBox(height: 20),
                _buildCurrentStatusSection(child),
                const SizedBox(height: 30),
                _buildGrowthChart(),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }


  Widget _buildChildHeader(AnakModel child, int ageInMonths) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: _primaryColor,
            child: const Icon(Icons.child_care, color: Colors.white, size: 40),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.namaAnak,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text("Usia: $ageInMonths bulan"),
                Text(
                    "Tgl Lahir: ${DateFormat('dd MMM yyyy').format(child.tanggalLahir)}"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatusSection(AnakModel child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
              child: _buildStatusCard("Berat Badan", "${child.beratBadan} kg",
                  Icons.monitor_weight)),
          const SizedBox(width: 12),
          Expanded(
              child: _buildStatusCard(
                  "Tinggi Badan", "${child.tinggiBadan} cm", Icons.height)),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: _primaryColor, size: 32),
          const SizedBox(height: 8),
          Text(title),
          Text(
            value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthChart() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 15),
              child: Text(
                'Grafik Pertumbuhan Anak',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor),
              ),
            ),
            DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    indicatorColor: _primaryColor,
                    labelColor: _primaryColor,
                    unselectedLabelColor: Colors.grey,
                    tabs: [
                      Tab(text: 'Berat Badan (kg)'),
                      Tab(text: 'Tinggi Badan (cm)'),
                    ],
                  ),
                  SizedBox(
                    height: 300,
                    child: FutureBuilder<List<GrowthRecordModel>>(
                      future: _growthRecordsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError ||
                            snapshot.data == null ||
                            snapshot.data!.isEmpty) {
                          return Center(
                            child: Text(snapshot.hasError
                                ? 'Error: ${snapshot.error}'
                                : 'Belum ada data pengukuran.'),
                          );
                        }

                        final records = snapshot.data!;

                        return TabBarView(
                          children: [
                            _buildLineChart(records, isWeight: true),
                            _buildLineChart(records, isWeight: false),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(List<GrowthRecordModel> records,
      {required bool isWeight}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: const FlTitlesData(show: true),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: records.asMap().entries.map((entry) {
                final index = entry.key.toDouble();
                final r = entry.value;

                return FlSpot(
                  index,
                  isWeight ? r.berat : r.tinggi,
                );
              }).toList(),
              dotData: const FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}
