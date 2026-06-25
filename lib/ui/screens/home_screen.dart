import 'package:engineering_service/ui/screens/hotline_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme.dart';
import '../../data/api_service.dart'; 
import 'requests_screen.dart';
import 'task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoadingProfile = true;
  bool _isLoadingTasks = true;
  
  TechnicianMeResponse? _profileData;
  List<ServiceRequest> _allTasks = []; // UPDATE: Simpan semua task untuk dihitung
  List<ServiceRequest> _myTasks = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // ====================================================================
  // UPDATE ARSITEKTUR: State Management yang Tahan Banting (Bulletproof)
  // ====================================================================
  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingProfile = true;
      _isLoadingTasks = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        if (mounted) {
          setState(() {
            _isLoadingProfile = false;
            _isLoadingTasks = false;
          });
        }
        return;
      }

      final apiService = ApiService();
      
      final responses = await Future.wait([
        apiService.getMe(token),
        apiService.getServiceRequests(token),
      ]);

      final profileResponse = responses[0] as ApiResponse<TechnicianMeResponse>;
      final tasksResponse = responses[1] as ApiResponse<List<ServiceRequest>>;

      if (mounted) {
        setState(() {
          if (profileResponse.success && profileResponse.data != null) {
            _profileData = profileResponse.data;
          }
          if (tasksResponse.success && tasksResponse.data != null) {
            _allTasks = tasksResponse.data!; // Simpan semua task buat dihitung
            _myTasks = _allTasks.take(3).toList(); // Ambil 3 aja buat list di bawah
          }
          
          _isLoadingProfile = false;
          _isLoadingTasks = false;
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat data di Home: $e");
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
          _isLoadingTasks = false;
        });
      }
    }
  }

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

  // UPDATE: Fungsi untuk menghitung jumlah task berdasarkan status
  String _getCountByStatus(List<String> statuses) {
    if (_isLoadingTasks) return '-';
    int count = _allTasks.where((task) {
      final status = task.status?.toLowerCase() ?? '';
      return statuses.contains(status);
    }).length;
    return count.toString();
  }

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
      body: RefreshIndicator(
        onRefresh: _loadInitialData,
        color: AppTheme.primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
              'Unit A-1808 • Tower A', // Idealnya diambil dari data dinamis
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // UPDATE: Overview sekarang pakai data Asli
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
                _overviewItem(_getCountByStatus(['new', 'submitted', 'assigned']), 'New Assigned'),
                _buildDivider(),
                _overviewItem(_getCountByStatus(['on the way', 'in progress']), 'In Progress'),
                _buildDivider(),
                _overviewItem(_getCountByStatus(['cancelled']), 'Cancelled'),
                _buildDivider(),
                _overviewItem(_getCountByStatus(['completed']), 'Completed'),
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
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RequestsScreen()),
                  );
                  if (result == true) {
                    _loadInitialData();
                  }
                },
              ),
              _quickAccessIcon(
                Icons.headset_mic_outlined, 
                'Hotline',
                onTap: () {
                  // UPDATE: Navigasi ke halaman Hotline
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HotlineScreen()),
                  );
                },
              ),
              _quickAccessIcon(
                Icons.build_circle_outlined, 
                'Work Order',
                onTap: () {
                  // TODO: Nanti disambungin kalau screen Work Order udah ada
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur Work Order segera hadir!')),
                  );
                }
              ),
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
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RequestsScreen()),
                  );
                  if (result == true) {
                    _loadInitialData();
                  }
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
                  onTap: () async {
                    if (task.id != null) {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailScreen(ticketId: task.id!),
                        ),
                      );
                      
                      // Jika TaskDetail/ActivityDetail memanggil Navigator.pop(context, true)
                      if (result == true) {
                        _loadInitialData(); // Panggil ulang API dan refresh layar
                      }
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
    VoidCallback? onTap, 
  }) {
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