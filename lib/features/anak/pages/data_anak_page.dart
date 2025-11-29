import 'package:flutter/material.dart';
// nanti dibuat

class DataAnakPage extends StatelessWidget {
  const DataAnakPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBBDEFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.asset('assets/logo.png', height: 80),
            const SizedBox(height: 20),
            const Text('Data Anak Anda',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Siapa yang akan kami pantau hari ini?'),
            const SizedBox(height: 30),
            TextField(
                decoration: InputDecoration(
                    hintText: 'Nama Lengkap Anak',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.person))),
            const SizedBox(height: 16),
            TextField(
                decoration: InputDecoration(
                    hintText: 'Tanggal Lahir',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.calendar_today))),
            const SizedBox(height: 16),
            TextField(
                decoration: InputDecoration(
                    hintText: 'Jenis Kelamin',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.wc))),
            const SizedBox(height: 16),
            TextField(
                decoration: InputDecoration(
                    hintText: 'Nama Posyandu Terdaftar',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.location_on))),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                // Nanti ke Home Orang Tua
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const Scaffold(
                            body: Center(child: Text('Home Orang Tua')))));
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30))),
              child: const Text('Lanjutkan',
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
