import 'package:flutter/material.dart';
import 'package:myapp/features/edukasi/controllers/edukasi_controller.dart';
import 'package:myapp/features/edukasi/models/edukasi_model.dart';

class EdukasiPage extends StatefulWidget {
  const EdukasiPage({super.key});

  @override
  State<EdukasiPage> createState() => _EdukasiPageState();
}

class _EdukasiPageState extends State<EdukasiPage> {
  final EdukasiController _controller = EdukasiController();

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edukasi', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: _backgroundColor,
        elevation: 0,
      ),
      body: FutureBuilder<List<EdukasiModel>>(
        future: _controller.getAllContent(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Gagal memuat konten edukasi: ${snapshot.error}'));
          }

          final contentList = snapshot.data ?? [];

          if (contentList.isEmpty) {
            return const Center(
                child: Text('Belum ada konten edukasi yang tersedia.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(15.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15.0,
              mainAxisSpacing: 15.0,
              childAspectRatio: 0.7,
            ),
            itemCount: contentList.length,
            itemBuilder: (context, index) {
              return _buildEdukasiCard(contentList[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildEdukasiCard(EdukasiModel item) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Buka konten: ${item.title} (URL: ${item.contentUrl})')),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: item.thumbnailUrl.isNotEmpty
                      ? Image.network(
                          item.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade300,
                              child: const Center(
                                  child: Icon(Icons.image_not_supported,
                                      color: Colors.grey)),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey.shade300,
                          child: const Center(
                              child: Icon(Icons.play_circle_outline,
                                  size: 50, color: Colors.grey)),
                        ),
                ),
                const Icon(Icons.play_arrow_outlined,
                    color: Colors.white, size: 40),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.creatorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
