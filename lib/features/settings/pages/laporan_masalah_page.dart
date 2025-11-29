import 'package:flutter/material.dart';
import 'package:myapp/features/settings/controllers/laporan_controller.dart';

class LaporMasalahPage extends StatefulWidget {
  const LaporMasalahPage({super.key});

  @override
  State<LaporMasalahPage> createState() => _LaporMasalahPageState();
}

class _LaporMasalahPageState extends State<LaporMasalahPage> {
  final _formKey = GlobalKey<FormState>();
  final LaporanController _controller = LaporanController();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedSubject;
  String? _selectedPosyandu;
  List<String> _posyanduOptions = [];

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  final List<String> _subjectOptions = [
    'Complaint',
    'Kendala Login',
    'Data Anak Tidak Muncul',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _loadPosyanduOptions();
  }

  Future<void> _loadPosyanduOptions() async {
    try {
      final list = await _controller.getPosyanduList();
      setState(() {
        _posyanduOptions = list;
      });
    } catch (e) {
      print('Error loading posyandu list: $e');
    }
  }

  void _showSubjectPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ..._subjectOptions
                .map((subject) => ListTile(
                      title: Text(subject),
                      onTap: () {
                        setState(() {
                          _selectedSubject = subject;
                        });
                        Navigator.pop(context);
                      },
                    ))
                ,
            const Divider(),
            ListTile(
              title: const Text('Batal',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  void _pickFile() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Simulasi: Membuka File Picker. Fitur ini hidup, namun paket file_picker tidak terinstal.')),
    );
  }

  void _handleSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedSubject == null || _selectedPosyandu == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Harap lengkapi Subjek dan Posyandu/Desa.')),
        );
        return;
      }

      try {
        await _controller.submitReport(
          subject: _selectedSubject!,
          posyandu: _selectedPosyandu!,
          email: _emailController.text,
          description: _descriptionController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Laporan berhasil dikirim! Kami akan segera menindaklanjuti.')),
          );
          Navigator.pop(context, true); // Kembali
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal mengirim laporan: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Laporan Masalah',
            style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: _backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Subjek Laporan',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              _buildDropdownField(
                value: _selectedSubject,
                hintText: 'Pilih Subjek',
                onTap: _showSubjectPicker,
                validator: (val) => val == null ? 'Wajib pilih subjek' : null,
              ),
              const SizedBox(height: 15),

             
              const Text('Posyandu/Desa',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              _buildDropdownField(
                value: _selectedPosyandu,
                hintText: 'Pilih Posyandu',
                items: _posyanduOptions,
                onChanged: (val) => setState(() => _selectedPosyandu = val),
                validator: (val) =>
                    val == null ? 'Wajib pilih posyandu/desa' : null,
              ),
              const SizedBox(height: 15),

              const Text('Email',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _emailController,
                hintText: 'Alamat email aktif',
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Email tidak boleh kosong';
                  }
                  
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(val)) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              const Text('Pesan/Deskripsi Masalah',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _descriptionController,
                hintText: 'Jelaskan kendala yang anda alami',
                maxLines: 5,
                validator: (val) => val!.isEmpty
                    ? 'Deskripsi masalah tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 20),

              _buildFileUploadSection(),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: 5,
                ),
                child: const Text('Kirim',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hintText,
        fillColor: Colors.white,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
    );
  }

  Widget _buildDropdownField({
    String? value,
    required String hintText,
    List<String>? items,
    Function(String?)? onChanged,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ?? hintText,
                  style: TextStyle(
                    color: value == null ? Colors.grey.shade600 : Colors.black,
                  ),
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: Colors.grey),
            ],
          ),
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        hintText: hintText,
        fillColor: Colors.white,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
      items: items?.map((String item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildFileUploadSection() {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.upload_file, size: 20, color: Colors.black54),
            SizedBox(width: 5),
            Text('Upload File', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Maksimal 5 MB, format JPG, PNG, PDF.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _pickFile,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: _primaryColor),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Text(fileName, style: TextStyle(color: Colors.black87)),
              Text('Pilih File', style: TextStyle(color: Colors.black87)),
              SizedBox(width: 8),
              Icon(Icons.folder_open, size: 20, color: _primaryColor),
            ],
          ),
        ),
      ],
    );
  }
}
