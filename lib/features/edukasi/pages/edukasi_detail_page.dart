import 'package:flutter/material.dart';
import 'package:myapp/features/edukasi/models/edukasi_model.dart';

class EdukasiDetailPage extends StatelessWidget {
  final EdukasiModel content;

  const EdukasiDetailPage({super.key, required this.content});

  static const Color _backgroundColor = Color(0xFFC7E6FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(content.title, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (content.thumbnailUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  content.thumbnailUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                    child: Icon(Icons.ondemand_video,
                        size: 50, color: Colors.grey)),
              ),

            const SizedBox(height: 20),

            // Judul
            Text(
              content.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Kreator
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 5),
                Text('Oleh: ${content.creatorName}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
            const Divider(height: 30),

            // Deskripsi
            Text(
              content.description.isEmpty
                  ? 'Deskripsi tidak tersedia.'
                  : content.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),

            const SizedBox(height: 30),

            if (content.contentUrl.isNotEmpty)
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Membuka URL: ${content.contentUrl}')),
                  );
                },
                icon: const Icon(Icons.link),
                label: const Text('Tonton/Baca Selengkapnya',
                    style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF027AB4),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
