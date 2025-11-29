import 'package:flutter/material.dart';
import 'package:myapp/features/antrian/controllers/antrian_controller.dart';
import 'package:myapp/features/orangtua/controllers/profile_orangtua_controller.dart'; // Untuk mendapatkan ID Anak

class AntrianPage extends StatefulWidget {
  const AntrianPage({super.key});

  @override
  State<AntrianPage> createState() => _AntrianPageState();
}

class _AntrianPageState extends State<AntrianPage> {
  final AntrianController _antrianController = AntrianController();
  final ProfileOrangTuaController _profileController =
      ProfileOrangTuaController();

  // Data anak
  String? _childId;

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  @override
  void initState() {
    super.initState();
    _loadChildId();
  }

  Future<void> _loadChildId() async {
    final summary = await _profileController.getChildSummary();
    if (summary != null && mounted) {
      setState(() {
        _childId = summary['childId'];
      });
    }
  }

  Future<void> _handleTakeQueue() async {
    if (_childId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Data anak belum dimuat.')),
      );
      return;
    }

    try {
      final newQueue = await _antrianController.takeNewQueue(_childId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nomor antrian $newQueue berhasil diambil!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil antrian: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_childId == null) {
      return const Scaffold(
        backgroundColor: _backgroundColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Antrian', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: _backgroundColor,
        elevation: 0,
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _antrianController.queueStatusStream(_childId!),
        builder: (context, snapshot) {
          String userQueueNumber = 'N/A';
          String currentQueueNumber = 'A-1';
          int remainingQueue = 0;

          if (snapshot.hasData) {
            userQueueNumber = snapshot.data!['userQueueNumber'] ?? 'N/A';
            currentQueueNumber = snapshot.data!['currentQueueNumber'] ?? 'A-1';
            remainingQueue = snapshot.data!['remainingQueue'] ?? 0;
          }
          final hasQueue = userQueueNumber != 'N/A';

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.group, size: 100, color: _primaryColor),
                  const SizedBox(height: 20),
                  const Text('Nomor Antrian Anda',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54)),
                  const SizedBox(height: 10),
                  Text(hasQueue ? userQueueNumber : 'N/A',
                      style: TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w900,
                          color:
                              hasQueue ? _primaryColor : Colors.grey.shade600)),
                  const SizedBox(height: 30),
                  if (!hasQueue)
                    ElevatedButton(
                      onPressed: _handleTakeQueue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        elevation: 5,
                      ),
                      child: const Text('Ambil Antrian',
                          style: TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  if (hasQueue)
                    const Text('Anda sudah memiliki antrian aktif',
                        style: TextStyle(
                            color: Colors.green, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 10)
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.access_time, color: _primaryColor),
                            const SizedBox(width: 10),
                            Text('Antrian saat ini:',
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 16)),
                            const Spacer(),
                            Text(currentQueueNumber,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(color: Colors.grey.shade200),
                        Text('Sisa $remainingQueue Antrian di depan Anda',
                            style: TextStyle(
                                fontSize: 16,
                                color: remainingQueue > 0
                                    ? Colors.red.shade600
                                    : Colors.green.shade600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
