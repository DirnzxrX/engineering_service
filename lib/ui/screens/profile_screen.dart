import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Sesuaikan kembali path import di bawah ini dengan struktur folder Anda
import 'package:engineering_service/ui/screens/auth/login_screen.dart';
import '../../core/theme.dart';
import '../../../data/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  TechnicianMeResponse? _profileData;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        setState(() {
          _errorMessage = 'Sesi tidak valid. Silakan login kembali.';
          _isLoading = false;
        });
        return;
      }

      final apiService = ApiService();
      final response = await apiService.getMe(token);

      if (response.success && response.data != null) {
        setState(() {
          _profileData = response.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan sistem.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: AppTheme.statusRed)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      // 1. Ambil instance SharedPreferences dan token yang masih tersimpan
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // 2. Jika token ada, panggil API Logout agar sesi di server terhapus
      if (token != null) {
        // (Opsional) Tampilkan indikator loading jika diperlukan
        // showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
        
        final apiService = ApiService();
        await apiService.logout(token); 
      }

      // 3. Hapus token dari memori lokal HP
      await prefs.remove('auth_token');
      
      if (!mounted) return;
      
      // 4. Arahkan kembali ke halaman Login dan hapus seluruh history stack
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    if (_errorMessage != null) {
      // LOGIKA BARU: Cek apakah error terkait autentikasi/sesi
      final bool isAuthError = _errorMessage!.toLowerCase().contains('sesi') || 
                               _errorMessage!.toLowerCase().contains('login');

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isAuthError ? Icons.lock_outline : Icons.error_outline, 
                size: 48, 
                color: isAuthError ? Colors.orange : AppTheme.statusRed
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                // LOGIKA BARU: Aksi tombol bergantung pada jenis error
                onPressed: isAuthError 
                    ? () {
                        // Jika sesi habis, navigasikan kembali ke LoginScreen
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      }
                    : _fetchProfileData, // Jika error sistem/jaringan, coba ambil data lagi
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(isAuthError ? 'Login Kembali' : 'Coba Lagi', style: const TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserInfoCard(),
          const SizedBox(height: 32),
          _buildSectionTitle('MY INFORMATION'),
          const SizedBox(height: 16),
          _buildMenuSection([
            _buildMenuItem(Icons.person_outline, 'Personal Information'),
            _buildMenuItem(Icons.work_outline, 'Work Information'),
            _buildMenuItem(Icons.workspace_premium_outlined, 'Skills & Certification', 
                           trailingText: _profileData?.profile?.skills != null ? 'Available' : null),
            _buildMenuItem(Icons.lock_outline, 'Change Password'),
            _buildMenuItem(Icons.notifications_none, 'Notification Preferences', isLast: true),
          ]),
          const SizedBox(height: 32),
          _buildSectionTitle('APP SETTINGS'),
          const SizedBox(height: 16),
          _buildMenuSection([
            _buildMenuItem(Icons.language, 'Language', trailingText: 'English'),
            _buildMenuItem(Icons.help_outline, 'Help & FAQ', isLast: true),
          ]),
          const SizedBox(height: 32),
          _buildLogoutButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildUserInfoCard() {
    final String? photoUrl = _profileData?.profile?.profilePhotoUrl;
    
    final String teamsDisplay = (_profileData?.teams != null && _profileData!.teams!.isNotEmpty) 
        ? _profileData!.teams!.join(', ') 
        : 'Belum ada tim';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                backgroundImage: photoUrl != null && photoUrl.isNotEmpty 
                    ? NetworkImage(photoUrl) 
                    : null,
                child: photoUrl == null || photoUrl.isEmpty
                    ? const Icon(Icons.person, size: 40, color: AppTheme.primaryColor)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profileData?.name ?? 'Nama Tidak Diketahui',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _profileData?.role?.toUpperCase() ?? 'TECHNICIAN',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      teamsDisplay,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.email_outlined, size: 16, color: AppTheme.textSecondary),
              const SizedBox(width: 8),
              Text(
                _profileData?.email ?? 'Email tidak tersedia',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 16, color: AppTheme.textSecondary),
              const SizedBox(width: 8),
              Text(
                _profileData?.mobileNo ?? 'Nomor telepon tidak tersedia',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 120,
            child: ElevatedButton(
              onPressed: () async {
                // TODO: 1. Buat EditProfileScreen terlebih dahulu.
                // TODO: 2. Arahkan pengguna ke sana dan passing _profileData agar form terisi nilai awal.
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Halaman Edit Profil belum diimplementasikan. Silakan hubungkan dengan form.'),
                    backgroundColor: AppTheme.primaryColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Edit Profile', style: TextStyle(fontSize: 12)),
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

  Widget _buildMenuSection(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isLast = false, String? trailingText}) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Icon(icon, color: AppTheme.primaryColor, size: 22),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailingText != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    trailingText,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 20),
            ],
          ),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Menu $title belum diimplementasikan.')),
            );
          },
        ),
        if (!isLast)
          const Divider(height: 1, indent: 16, endIndent: 16, color: AppTheme.dividerColor),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _handleLogout,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.statusRed,
          side: const BorderSide(color: AppTheme.statusRed, width: 1),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Logout',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}