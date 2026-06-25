import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Sesuaikan kembali path import di bawah ini dengan struktur folder Anda
import '../../core/theme.dart';
import '../../../data/api_service.dart';
import 'package:engineering_service/ui/screens/auth/login_screen.dart'; // Untuk redirect jika sesi habis

class HotlineScreen extends StatefulWidget {
  const HotlineScreen({super.key});

  @override
  State<HotlineScreen> createState() => _HotlineScreenState();
}

class _HotlineScreenState extends State<HotlineScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  HotlineResponse? _hotlineData;

  @override
  void initState() {
    super.initState();
    _fetchHotlineData();
  }

  Future<void> _fetchHotlineData() async {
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
      final response = await apiService.getHotline(token);

      if (response.success && response.data != null) {
        setState(() {
          _hotlineData = response.data;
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
        _errorMessage = 'Terjadi kesalahan sistem atau jaringan.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Engineering Hotline'),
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
                onPressed: isAuthError 
                    ? () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      }
                    : _fetchHotlineData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  isAuthError ? 'Login Kembali' : 'Coba Lagi', 
                  style: const TextStyle(color: Colors.white)
                ),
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
          _buildImmediateAssistanceCard(),
          const SizedBox(height: 32),
          const Text(
            'HOTLINE NUMBERS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          
          // Data Hotline Dinamis dari API
          if (_hotlineData != null)
            _buildHotlineItem(
              icon: Icons.support_agent,
              iconColor: AppTheme.primaryColor,
              iconBgColor: AppTheme.primaryColor.withOpacity(0.1),
              title: _hotlineData!.name ?? 'Engineering Admin',
              phone: _hotlineData!.phone ?? 'Tidak ada nomor',
              availability: _hotlineData!.note ?? 'Available',
            ),
            
          const SizedBox(height: 12),
          
          // Item di bawah ini adalah data statis (bisa Anda hapus jika API nantinya mengirimkan List/Array)
          _buildHotlineItem(
            icon: Icons.build_circle_outlined,
            iconColor: AppTheme.accentColor,
            iconBgColor: AppTheme.accentColor.withOpacity(0.1),
            title: 'Maintenance Support',
            phone: '021 - 1234 - 5679',
            availability: '07:00 - 22:00',
          ),
          const SizedBox(height: 12),
          _buildHotlineItem(
            icon: Icons.flash_on_outlined,
            iconColor: AppTheme.statusRed,
            iconBgColor: AppTheme.statusRed.withOpacity(0.1),
            title: 'Electrical Emergency',
            phone: '021 - 1234 - 5680',
            availability: '24/7 Available',
          ),
          const SizedBox(height: 12),
          _buildHotlineItem(
            icon: Icons.water_drop_outlined,
            iconColor: AppTheme.statusBlue,
            iconBgColor: AppTheme.statusBlue.withOpacity(0.1),
            title: 'Plumbing Emergency',
            phone: '021 - 1234 - 5681',
            availability: '24/7 Available',
          ),
          const SizedBox(height: 12),
          _buildHotlineItem(
            icon: Icons.security_outlined,
            iconColor: AppTheme.statusGreen,
            iconBgColor: AppTheme.statusGreen.withOpacity(0.1),
            title: 'Security Control Room',
            phone: '021 - 1234 - 5682',
            availability: '24/7 Available',
          ),
        ],
      ),
    );
  }

  Widget _buildImmediateAssistanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone_in_talk,
                  color: AppTheme.accentColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need Immediate Assistance?',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Our engineering team is ready\nto help you 24/7.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: Tambahkan aksi untuk menelepon nomor utama
                if (_hotlineData?.phone != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Memanggil ${_hotlineData!.phone}...')),
                  );
                }
              },
              icon: const Icon(Icons.phone),
              label: const Text('Call Admin'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotlineItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String phone,
    required String availability,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  phone,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  availability,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Membuka telepon ke $phone')),
               );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentColor,
              side: const BorderSide(color: AppTheme.accentColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }
}