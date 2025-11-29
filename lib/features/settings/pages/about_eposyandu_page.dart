import 'package:flutter/material.dart';

class AboutEPosyanduPage extends StatelessWidget {
  const AboutEPosyanduPage({super.key});

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  // Deskripsi aplikasi
  final String _appDescription = """
E-Posyandu merupakan sebuah platform layanan kesehatan ibu dan anak yang dikembangkan untuk membantu modernisasi Posyandu di Indonesia. Berawal dari kebutuhan untuk meningkatkan kualitas pencatatan, pemantauan, dan pelayanan kesehatan masyarakat, e-Posyandu hadir untuk membawa kemudahan bagi kader, orang tua, dan tenaga kesehatan dalam menjalankan aktivitas Posyandu dengan lebih efektif.

Di e-Posyandu, kami berusaha mewujudkan mimpi untuk menjadi aplikasi kesehatan masyarakat yang terpercaya di Indonesia. Dengan pendekatan digital “Smart Health Service”, e-Posyandu menghilangkan batas antara layanan manual dan sistem online, sehingga seluruh proses—mulai dari pencatatan tumbuh kembang, pemantauan imunisasi, hingga mengelola jadwal Posyandu—dapat dilakukan secara cepat, akurat, dan terintegrasi. Kami belajar setiap hari untuk memastikan pengguna mendapatkan pengalaman terbaik melalui teknologi yang mudah, aman, dan ramah digunakan.

Impian kami adalah menjadi platform kesehatan ibu dan anak terdepan di Indonesia yang mampu memberikan layanan berkualitas tinggi dengan akses yang terjangkau bagi semua lapisan masyarakat. Dengan menggabungkan inovasi teknologi dan pelayanan yang berfokus pada kebutuhan pengguna, kami berkomitmen memberikan pengalaman yang lebih efisien bagi orang tua dan kader. Kami percaya bahwa melalui e-Posyandu, setiap keluarga dapat menikmati kemudahan memantau tumbuh kembang buah hati mereka, kapan saja dan di mana saja—membawa kenyamanan dan ketenangan dalam genggaman setiap hari.
""";

  @override
  Widget build(BuildContext context) {
    // ✔ Diperbaiki
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tentang E-Posyandu',
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // LOGO
            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/eposyandu_logo.png',
                    height: 100,
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'E-Posyandu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                  const Text(
                    'Versi 1.0.0 (Beta)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // DESKRIPSI
            Text(
              _appDescription,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 40),

            // TAMBAHAN
            _buildInfoTile(
              Icons.privacy_tip,
              'Kebijakan Privasi',
              'Baca bagaimana kami mengelola data Anda.',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Simulasi: Membuka Kebijakan Privasi')),
                );
              },
            ),
            _buildInfoTile(
              Icons.article,
              'Syarat & Ketentuan',
              'Perjanjian penggunaan aplikasi.',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Simulasi: Membuka Syarat & Ketentuan')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: _primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}
