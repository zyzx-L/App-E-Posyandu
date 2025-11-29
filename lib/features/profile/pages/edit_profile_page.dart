import 'package:flutter/material.dart';
import 'package:myapp/features/profile/controllers/edit_profile_controller.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const Color _primaryColor = Colors.blue;
  String? _currentAvatarUrl;

  late final EditProfileController _controller;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _selectedGender;

  final List<String> _defaultAvatars = [
    'assets/avatars/avatar_female_pink.png',
    'assets/avatars/avatar_female_brown.png',
    'assets/avatars/avatar_female_red.png',
    'assets/avatars/avatar_male_green.png',
    'assets/avatars/avatar_male_suit.png',
    'assets/avatars/avatar_male_brown.png',
  ];

  @override
  void initState() {
    super.initState();
    _controller = EditProfileController();
    _loadProfileData();
  }

  void _loadProfileData() {
    _currentAvatarUrl = _defaultAvatars.first;
    _usernameController.text = 'Bidan Amanda';
    _selectedGender = 'Perempuan';
  }

  void _handleSaveProfile() async {
    final success = await _controller.saveProfile(
      username: _usernameController.text,
      bio: _bioController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      gender: _selectedGender,
      avatarUrl: _currentAvatarUrl,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(success
                ? 'Profil berhasil disimpan!'
                : 'Gagal menyimpan profil.')),
      );
      if (success) {
        Navigator.pop(context);
      }
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Sumber Foto Profil',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),

              // Pilihan 1: Pilih dari Galeri
              ListTile(
                leading: const Icon(Icons.photo_library, color: _primaryColor),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),

              // Pilihan 2: Gunakan Avatar
              ListTile(
                leading: const Icon(Icons.face_retouching_natural,
                    color: _primaryColor),
                title: const Text('Gunakan Avatar'),
                onTap: () {
                  Navigator.pop(context);
                  _showAvatarGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImageFromGallery() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Simulasi: Membuka Galeri untuk memilih foto.')),
    );
  }

  void _showAvatarGallery() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Pilih Avatar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: _defaultAvatars.length,
                  itemBuilder: (context, index) {
                    final avatarPath = _defaultAvatars[index];
                    final isSelected = _currentAvatarUrl == avatarPath;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentAvatarUrl = avatarPath;
                        });
                        _controller.updateAvatar(
                            'Avatar dipilih: ${avatarPath.split('/').last}');
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Avatar berhasil diperbarui!')),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected ? _primaryColor : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                  color: _primaryColor.withOpacity(0.5),
                                  blurRadius: 5),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            avatarPath,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil saya'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // 1. Bagian Foto Profil
            _buildProfilePictureSection(),
            const SizedBox(height: 30),

            // 2. Bagian Form Input
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildTextField(
                    controller: _usernameController,
                    label: 'Nama Pengguna',
                    icon: Icons.person,
                  ),
                  _buildTextField(
                    controller: _bioController,
                    label: 'Bio',
                    icon: Icons.info,
                  ),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'No. Telepon',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  _buildGenderDropdown(),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _handleSaveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  'Simpan',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePictureSection() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[300],
          ),
          child: Stack(
            children: [
              Center(
                child: _currentAvatarUrl != null &&
                        _currentAvatarUrl!.isNotEmpty
                    ? ClipOval(
                        child: _currentAvatarUrl!.startsWith('assets/')
                            ? Image.asset(
                                _currentAvatarUrl!,
                                fit: BoxFit.cover,
                                width: 120,
                                height: 120,
                              )
                            : Image.network(
                                _currentAvatarUrl!,
                                fit: BoxFit.cover,
                                width: 120,
                                height: 120,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person,
                                        size: 70, color: Colors.white),
                              ),
                      )
                    : const Icon(Icons.person, size: 70, color: Colors.white),
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),

        // Tombol Ubah Foto Profil
        ElevatedButton(
          onPressed: _showImageSourceOptions,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Ubah Foto Profil',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Jenis Kelamin',
          prefixIcon: const Icon(Icons.transgender, color: Colors.grey),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
        ),
        initialValue: _selectedGender,
        hint: const Text('Pilih Jenis Kelamin'),
        items: ['Laki-laki', 'Perempuan']
            .map((String gender) => DropdownMenuItem<String>(
                  value: gender,
                  child: Text(gender),
                ))
            .toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedGender = newValue;
          });
        },
      ),
    );
  }
}
