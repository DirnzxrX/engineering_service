import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // <-- TAMBAHAN WAJIB UNTUK kIsWeb

import '../../core/theme.dart';
import '../../data/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  final TechnicianMeResponse? currentProfile;

  const EditProfileScreen({super.key, this.currentProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileNoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  final _skillsController = TextEditingController();
  final _certificationsController = TextEditingController();

  bool _notificationEnabled = false;
  bool _obscurePassword = true;
  bool _obscurePasswordConfirm = true;
  bool _isLoading = false;
  
  AppFile? _newProfilePhoto;

  @override
  void initState() {
    super.initState();
    _populateInitialData();
  }

  void _populateInitialData() {
    if (widget.currentProfile != null) {
      final p = widget.currentProfile!;
      _nameController.text = p.name ?? '';
      _emailController.text = p.email ?? '';
      _mobileNoController.text = p.mobileNo ?? '';
      
      if (p.profile != null) {
        _skillsController.text = p.profile!.skills ?? '';
        _certificationsController.text = p.profile!.certifications ?? '';
        _notificationEnabled = p.profile!.notificationEnabled == '1' || p.profile!.notificationEnabled == 'true';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileNoController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _skillsController.dispose();
    _certificationsController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true, // Wajib true agar web bisa ambil bytes
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.single;
      setState(() {
        _newProfilePhoto = AppFile(
          name: file.name,
          path: kIsWeb ? null : file.path, // <-- SOLUSI ERROR WEB
          bytes: file.bytes,
        );
      });
    }
  }

  void _showSnack(String message, {Color background = AppTheme.statusRed}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: background, duration: const Duration(seconds: 3)),
    );
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text.isNotEmpty && _passwordController.text != _passwordConfirmController.text) {
      _showSnack('Konfirmasi password tidak cocok dengan password baru.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      setState(() => _isLoading = false);
      _showSnack('Sesi Anda telah habis. Silakan login kembali.');
      return;
    }

    final apiService = ApiService();
    final response = await apiService.updateProfile(
      token: token,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      mobileNo: _mobileNoController.text.trim(),
      password: _passwordController.text.isNotEmpty ? _passwordController.text : null,
      passwordConfirmation: _passwordConfirmController.text.isNotEmpty ? _passwordConfirmController.text : null,
      notificationEnabled: _notificationEnabled,
      skills: _skillsController.text.trim(),
      certifications: _certificationsController.text.trim(),
      profilePhoto: _newProfilePhoto,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    if (response.success) {
      _showSnack('Profil berhasil diperbarui!', background: AppTheme.statusGreen);
      Navigator.pop(context, true); 
    } else {
      _showSnack(response.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPhotoPicker(),
              const SizedBox(height: 32),
              
              _buildSectionTitle('INFORMASI PERSONAL'),
              const SizedBox(height: 16),
              _buildTextField(label: 'Nama Lengkap', controller: _nameController, icon: Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(label: 'Email', controller: _emailController, icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              _buildTextField(label: 'Nomor HP', controller: _mobileNoController, icon: Icons.phone_outlined, keyboardType: TextInputType.phone),
              
              const SizedBox(height: 32),
              _buildSectionTitle('KEAMANAN (Opsional)'),
              const SizedBox(height: 8),
              const Text(
                'Kosongkan jika tidak ingin mengubah password.',
                style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              _buildPasswordField(
                label: 'Password Baru', 
                controller: _passwordController, 
                isObscure: _obscurePassword, 
                onToggle: () => setState(() => _obscurePassword = !_obscurePassword)
              ),
              const SizedBox(height: 16),
              _buildPasswordField(
                label: 'Konfirmasi Password', 
                controller: _passwordConfirmController, 
                isObscure: _obscurePasswordConfirm, 
                onToggle: () => setState(() => _obscurePasswordConfirm = !_obscurePasswordConfirm)
              ),

              const SizedBox(height: 32),
              _buildSectionTitle('PROFESIONAL & PREFERENSI'),
              const SizedBox(height: 16),
              _buildTextField(label: 'Keahlian (Skills)', controller: _skillsController, icon: Icons.build_circle_outlined, hint: 'Misal: AC, Kelistrikan, Plumbing'),
              const SizedBox(height: 16),
              _buildTextField(label: 'Sertifikasi', controller: _certificationsController, icon: Icons.workspace_premium_outlined, hint: 'Misal: K3 Umum, Sertifikat Teknisi AC'),
              const SizedBox(height: 24),
              
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: SwitchListTile(
                  title: const Text('Aktifkan Notifikasi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Terima notifikasi untuk tiket dan jadwal baru.', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  activeColor: AppTheme.primaryColor,
                  value: _notificationEnabled,
                  onChanged: (val) => setState(() => _notificationEnabled = val),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.dividerColor)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24, height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Simpan Perubahan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPicker() {
    Widget imageWidget;
    if (_newProfilePhoto != null && _newProfilePhoto!.bytes != null) {
      imageWidget = Image.memory(_newProfilePhoto!.bytes!, fit: BoxFit.cover);
    } else if (widget.currentProfile?.profile?.profilePhotoUrl != null) {
      imageWidget = Image.network(widget.currentProfile!.profile!.profilePhotoUrl!, fit: BoxFit.cover);
    } else {
      imageWidget = const Icon(Icons.person, size: 50, color: AppTheme.primaryColor);
    }

    return Center(
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryColor, width: 2),
            ),
            child: ClipOval(child: imageWidget),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickPhoto,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: AppTheme.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        labelStyle: const TextStyle(color: AppTheme.textSecondary),
        prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryColor),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label tidak boleh kosong';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool isObscure,
    required VoidCallback onToggle,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppTheme.textSecondary),
        prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textSecondary, size: 20),
        suffixIcon: IconButton(
          icon: Icon(isObscure ? Icons.visibility : Icons.visibility_off, color: AppTheme.textSecondary, size: 20),
          onPressed: onToggle,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryColor),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}