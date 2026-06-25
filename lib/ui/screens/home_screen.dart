import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Sesuaikan kembali path import di bawah ini dengan struktur folder Anda
import '../../core/theme.dart';
import '../../../data/api_service.dart';
import 'requests_screen.dart'; // Tambahkan import halaman RequestsScreen
import 'task_detail_screen.dart'; // Import halaman Detail Tugas

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoadingProfile = true;
  bool _isLoadingTasks = true;
  
  TechnicianMeResponse? _profileData;
  List<ServiceRequest> _myTasks = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        final apiService = ApiService();
        
        // 1. Fetch Data Profile
        final profileResponse = await apiService.getMe(token);
        if (profileResponse.success && profileResponse.data != null && mounted) {
          setState(() {
            _profileData = profileResponse.data;
            _isLoadingProfile = false;
          });
        }

        // 2. Fetch Data Tasks/Service Requests
        final tasksResponse = await apiService.getServiceRequests(token);
        if (tasksResponse.success && tasksResponse.data != null && mounted) {
          setState(() {
            // Ambil maksimal 3 tugas terbaru untuk ditampilkan di Home
            _myTasks = tasksResponse.data!.take(3).toList();
            _isLoadingTasks = false;
          });
        } else if (mounted) {
          setState(() {
            _isLoadingTasks = false;
          });
        }
        return;
      }
    } catch (e) {
      debugPrint("Gagal memuat data di Home: $e");
    }

    if (mounted) {
      setState(() {
        _isLoadingProfile = false;
        _isLoadingTasks = false;
      });
    }
  }

  // Fungsi untuk mendapatkan sapaan berdasarkan waktu lokal HP
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  // Fungsi Helper Menyesuaikan Warna Prioritas
  Color _getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'high':
      case 'emergency':
        return AppTheme.statusRed;
      case 'medium':
        return AppTheme.statusYellow;
      case 'low':
        return AppTheme.statusGreen;
      default:
        return AppTheme.textSecondary;
    }
  }

  // Fungsi Helper Menyesuaikan Warna Status
  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'new':
      case 'submitted':
        return AppTheme.accentColor;
      case 'assigned':
      case 'on the way':
        return AppTheme.statusYellow;
      case 'in progress':
        return AppTheme.statusBlue;
      case 'completed':
        return AppTheme.statusGreen;
      case 'cancelled':
        return AppTheme.statusRed;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildOverview(),
            const SizedBox(height: 24),
            _buildQuickAccess(),
            const SizedBox(height: 24),
            _buildAdminContact(),
            const SizedBox(height: 24),
            _buildMyTasks(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final String firstName = _profileData?.name?.split(' ').first ?? 'Technician';

    return Container(
      padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 30),
      decoration: const BoxDecoration(
        color: AppTheme.primaryColor,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F1E36), Color(0xFF1A2E4F)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Engineering Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.notifications_none, color: Colors.white),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.warning_amber_rounded, color: AppTheme.statusRed, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'SOS',
                          style: TextStyle(
                            color: AppTheme.statusRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          if (_isLoadingProfile)
            const SizedBox(
              height: 32, 
              width: 32, 
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
            )
          else
            Text(
              '${_getGreeting()},\n$firstName 👋',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Unit A-1808 • Tower A', // Statis sementara
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    return Transform.translate(
      offset: const Offset(0, -20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's Overview",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _overviewItem('12', 'New Assigned'),
                _buildDivider(),
                _overviewItem('8', 'In Progress'),
                _buildDivider(),
                _overviewItem('3', 'Pending Approval'),
                _buildDivider(),
                _overviewItem('45', 'Completed'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 60,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
            maxLines: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppTheme.dividerColor,
    );
  }

  Widget _buildQuickAccess() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'QUICK ACCESS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _quickAccessIcon(
                Icons.assignment_ind_outlined, 
                'My Tasks',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RequestsScreen()),
                  );
                },
              ),
              _quickAccessIcon(Icons.calendar_month_outlined, 'Schedule'),
              _quickAccessIcon(Icons.build_circle_outlined, 'Work Order'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickAccessIcon(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Icon(icon, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminContact() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ADMIN CONTACT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppTheme.scaffoldBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.phone_outlined, size: 20, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Call Admin', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('0812 - 3456 - 7890', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyTasks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MY TASKS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RequestsScreen()),
                  );
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          if (_isLoadingTasks)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(color: AppTheme.primaryColor),
              )
            )
          else if (_myTasks.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Belum ada tugas saat ini.',
                  style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.7)),
                ),
              ),
            )
          else
            // Mapping List API ke bentuk widget Card dengan interaksi onTap
            ..._myTasks.map((task) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _taskCard(
                  status: task.status ?? 'New',
                  statusColor: _getStatusColor(task.status),
                  title: task.title ?? 'No Title',
                  reqId: task.ticketNumber ?? '-',
                  location: task.resident?.unit ?? 'General Area',
                  priority: task.priority ?? 'Low',
                  priorityColor: _getPriorityColor(task.priority),
                  time: task.scheduledAt != null ? 'Sched: ${task.scheduledAt}' : 'ASAP',
                  progress: (task.status?.toLowerCase() == 'in progress') ? 0.5 : 0.0,
                  // UPDATE: Tambahkan navigasi memuat ID tugas
                  onTap: () {
                    if (task.id != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailScreen(ticketId: task.id!),
                        ),
                      );
                    }
                  },
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _taskCard({
    required String status,
    required Color statusColor,
    required String title,
    required String reqId,
    required String location,
    required String priority,
    required Color priorityColor,
    required String time,
    required double progress,
    VoidCallback? onTap, // Parameter baru agar kartu bisa disentuh
  }) {
    // UPDATE: Bungkus kartu dengan GestureDetector
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: statusColor.withOpacity(0.5)),
              ),
              child: Text(
                status,
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(reqId, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 12, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(location, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Text(priority, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 4),
                        CircleAvatar(radius: 3, backgroundColor: priorityColor),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(time, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ],
            ),
            if (progress > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppTheme.dividerColor,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.statusBlue),
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}