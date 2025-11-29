// file: lib/features/orangtua/pages/data_anak_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Tambahkan paket intl di pubspec.yaml jika belum ada
import 'package:myapp/features/anak/models/anak_model.dart';
import 'package:myapp/features/anak/controllers/anak_controller.dart';
import 'package:myapp/features/orangtua/pages/home_orangtua_page.dart'; // Navigasi ke Home

class DataAnakPage extends StatefulWidget {
  const DataAnakPage({super.key});

  @override
  State<DataAnakPage> createState() => _DataAnakPageState();
}

class _DataAnakPageState extends State<DataAnakPage> {
  final _formKey = GlobalKey<FormState>();
  final AnakController _controller = AnakController();

  // Controllers
  final _namaController = TextEditingController();
  final _posyanduController = TextEditingController();
  final _beratLahirController = TextEditingController();
  final _tinggiLahirController = TextEditingController();
  final _tglLahirController = TextEditingController();

  // Form State
  DateTime? _selectedDate;
  String? _jenisKelamin;
  bool _isLoading = false;

  // Warna latar belakang (dari desain sebelumnya)
  static const Color _backgroundColor = Color(0xFFC7E6FF);
  static const Color _primaryColor = Color(0xFF027AB4);

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _tglLahirController.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || _jenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi semua data')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newAnak = AnakModel(
        namaAnak: _namaController.text.trim(),
        tanggalLahir: _selectedDate!,
        jenisKelamin: _jenisKelamin!,
        posyanduTerdaftar: _posyanduController.text.trim(),
        beratLahirKg: double.parse(_beratLahirController.text.trim()),
        beratBadan: double.parse(_beratLahirController.text.trim()),
        tinggiLahirCm: double.parse(_tinggiLahirController.text.trim()),
        tinggiBadan: double.parse(_tinggiLahirController.text.trim()),
      );

      await _controller.simpanDataAnak(newAnak);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data anak berhasil disimpan!')),
        );
        // Navigasi ke halaman home Orang Tua setelah berhasil simpan
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeOrangTuaPage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.only(
                  top: 50, bottom: 20, left: 20, right: 20),
              color: _backgroundColor,
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back,
                            size: 30, color: Colors.black),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  // Logo/Gambar Anak
                  // Ganti dengan Image.asset jika memiliki aset
                  const Icon(Icons.favorite, size: 50, color: Colors.green),
                  const SizedBox(height: 10),
                  const Text('Data Anak Anda',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor)),
                ],
              ),
            ),

            // Form Konten
            Container(
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Siapa yang akan kami pantau hari ini?',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor),
                    ),
                    const SizedBox(height: 5),
                    const Text('Mohon lengkapi data dasar anak anda',
                        style: TextStyle(fontSize: 16, color: Colors.black54)),
                    const SizedBox(height: 30),

                    // Placeholder Gambar Bayi
                    const Center(
                        child: Icon(Icons.child_care,
                            size: 80, color: Colors.blueGrey)),
                    const SizedBox(height: 30),

                    // 1. Nama Lengkap Anak
                    _buildTextField(
                      controller: _namaController,
                      hintText: 'Nama Lengkap Anak',
                      icon: Icons.sentiment_satisfied_alt,
                    ),
                    const SizedBox(height: 20),

                    // 2. Tanggal Lahir
                    _buildDateField(),
                    const SizedBox(height: 20),

                    // 3. Jenis Kelamin
                    _buildGenderSelector(),
                    const SizedBox(height: 20),

                    // 4. Nama Posyandu Terdaftar
                    _buildTextField(
                      controller: _posyanduController,
                      hintText: 'Nama Posyandu Terdaftar',
                      icon: Icons.location_on,
                    ),
                    const SizedBox(height: 20),

                    // 5. Berat dan Tinggi Lahir
                    _buildBirthMeasurementFields(),
                    const SizedBox(height: 40),

                    // Tombol Lanjutkan
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlue.shade600,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Lanjutkan',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Pembantu Form ---

  Widget _buildTextField(
      {required TextEditingController controller,
      required String hintText,
      required IconData icon}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(icon, color: _primaryColor),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
        validator: (value) =>
            (value == null || value.isEmpty) ? '$hintText harus diisi' : null,
      ),
    );
  }

  Widget _buildDateField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextFormField(
        controller: _tglLahirController,
        readOnly: true,
        onTap: _pickDate,
        decoration: InputDecoration(
          hintText: 'Tanggal Lahir',
          prefixIcon: const Icon(Icons.calendar_today, color: _primaryColor),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
        validator: (value) =>
            (_selectedDate == null) ? 'Tanggal lahir harus diisi' : null,
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      children: [
        // Tombol Laki-laki
        Expanded(
          child: _buildGenderButton('Laki-laki', Icons.male),
        ),
        const SizedBox(width: 15),
        // Tombol Perempuan
        Expanded(
          child: _buildGenderButton('Perempuan', Icons.female),
        ),
      ],
    );
  }

  Widget _buildGenderButton(String gender, IconData icon) {
    bool isSelected = _jenisKelamin == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _jenisKelamin = gender;
        });
      },
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: isSelected ? Colors.lightBlue.shade100 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? _primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? _primaryColor : Colors.grey),
            const SizedBox(width: 8),
            Text(gender,
                style: TextStyle(
                    color: isSelected ? _primaryColor : Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildBirthMeasurementFields() {
    return Row(
      children: [
        // Berat Lahir (kg)
        Expanded(
          child: _buildNumberField(
            controller: _beratLahirController,
            hintText: 'Berat badan saat lahir (kg)',
            icon: Icons.scale,
          ),
        ),
        const SizedBox(width: 15),
        // Tinggi Lahir (cm)
        Expanded(
          child: _buildNumberField(
            controller: _tinggiLahirController,
            hintText: 'Tinggi badan saat lahir (cm)',
            icon: Icons.height,
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField(
      {required TextEditingController controller,
      required String hintText,
      required IconData icon}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(icon, color: _primaryColor),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Diperlukan';
          }
          if (double.tryParse(value) == null) {
            return 'Angka tidak valid';
          }
          return null;
        },
      ),
    );
  }
}
