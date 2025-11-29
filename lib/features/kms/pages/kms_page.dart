import 'package:flutter/material.dart';

class KMSPage extends StatelessWidget {
  const KMSPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KMS dan Data'),
        actions: const [
          Icon(Icons.more_vert),
          SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.baby_changing_station,
                  size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              Text(
                'Halaman KMS dan Data',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              const Text(
                  'Silakan isi implementasi Kartu Menuju Sehat di sini.'),
            ],
          ),
        ),
      ),
    );
  }
}
