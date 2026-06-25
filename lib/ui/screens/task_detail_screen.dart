import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Sesuaikan kembali path import di bawah ini dengan struktur folder Anda
import '../../core/theme.dart';
import '../../../data/api_service.dart';
import 'activity_detail_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final int ticketId;

  const TaskDetailScreen({super.key, required this.ticketId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _isLoading = true;
  bool _isActionLoading = false;
  String? _errorMessage;
  ServiceRequest? _taskDetail;

  @override
  void initState() {
    super.initState();
    _fetchTaskDetail();
  }

  Future<void> _fetchTaskDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        final apiService = ApiService();
        final response = await apiService.getServiceRequestDetail(token, widget.ticketId);

        if (response.success && response.data != null && mounted) {
          setState(() {
            _taskDetail = response.data;
            _isLoading = false;
          });
        } else if (mounted) {
          setState(() {
            _errorMessage = response.message;
            _isLoading = false;
          });
        }
      } else if (mounted) {
        setState(() {
          _errorMessage = 'Sesi tidak valid. Silakan login kembali.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Terjadi kesalahan sistem atau jaringan.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openActivityDetail({required String initialStatus}) async {
    final task = _taskDetail;
    if (task == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActivityDetailScreen(
          ticketId: widget.ticketId,
          title: task.title?.toString() ?? 'No Title',
          reqId: task.ticketNumber?.toString() ?? 'NO-ID',
          location: task.resident?.unit?.toString() ?? 'General Area',
          status: initialStatus,
          statusColor: AppTheme.statusYellow,
          priority: task.priority?.toString() ?? 'Medium',
          priorityColor: _getPriorityColor(task.priority?.toString()),
        ),
      ),
    );

    // Refresh detail screen jika kembali dari activity screen membawa status true (update)
    if (result == true && mounted) {
      _fetchTaskDetail();
    }
  }

  Future<void> _handleOnTheWay() async {
    final task = _taskDetail;
    if (task == null) return;

    final String currentStatus = task.status?.toString().toLowerCase() ?? '';

    // GUARD PERLINDUNGAN EKSTRA: Cegah eksekusi jika UI secara ajaib menembus pembatasan status
    if (currentStatus == 'completed' || currentStatus == 'cancelled' || currentStatus == 'submitted') {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(
           content: Text('Tugas ini sudah selesai atau tidak bisa diproses lagi.'),
           backgroundColor: AppTheme.statusRed,
         ),
       );
       return;
    }

    if (currentStatus == 'on the way' || currentStatus == 'in progress') {
      await _openActivityDetail(initialStatus: task.status?.toString() ?? 'On The Way');
      return;
    }

    setState(() {
      _isActionLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isActionLoading = false;
          _errorMessage = 'Sesi tidak valid. Silakan login kembali.';
        });
        return;
      }

      final apiService = ApiService();
      final response = await apiService.markServiceRequestOnTheWay(
        token: token,
        ticketId: widget.ticketId,
        estimatedArrivalMinutes: 15,
      );

      if (!mounted) return;

      if (response.success) {
        setState(() {
          _isActionLoading = false;
        });

        await _fetchTaskDetail();
        await _openActivityDetail(initialStatus: 'On The Way');
      } else {
        setState(() {
          _isActionLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: AppTheme.statusRed,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isActionLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat memulai tugas.'),
          backgroundColor: AppTheme.statusRed,
        ),
      );
    }
  }

  // Helper Warna Prioritas
  Color _getPriorityColor(String? priority) {
    final p = priority?.toString().toLowerCase();
    switch (p) {
      case 'high':
      case 'emergency': return AppTheme.statusRed;
      case 'medium': return AppTheme.statusYellow;
      case 'low': return AppTheme.statusGreen;
      default: return AppTheme.textSecondary;
    }
  }

  // Helper Warna Status
  Color _getStatusColor(String? status) {
    final s = status?.toString().toLowerCase();
    switch (s) {
      case 'new':
      case 'submitted': return AppTheme.accentColor;
      case 'assigned':
      case 'on the way': return AppTheme.statusYellow;
      case 'in progress': return AppTheme.statusBlue;
      case 'completed': return AppTheme.statusGreen;
      case 'cancelled': return AppTheme.statusRed;
      default: return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Task Detail', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0.0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Berikan sinyal 'true' ke halaman sebelumnya (Home/Requests) agar mereka tahu data mungkin sudah update
            Navigator.pop(context, true); 
          },
        ),
      ),
      bottomNavigationBar: _taskDetail == null
          ? null
          : _buildBottomAction(_taskDetail!.status?.toString() ?? 'Unknown'),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }

    if (_errorMessage != null || _taskDetail == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.error_outline, size: 48.0, color: AppTheme.statusRed),
            const SizedBox(height: 16.0),
            Text(_errorMessage ?? 'Data tidak ditemukan', style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _fetchTaskDetail,
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final task = _taskDetail!;
    // Pastikan konversi tipe data yang aman sebelum digunakan di Widget Tree
    final String taskStatus = task.status?.toString() ?? 'Unknown';
    final String taskPriority = task.priority?.toString() ?? 'Low';
    
    final statusColor = _getStatusColor(taskStatus);
    final priorityColor = _getPriorityColor(taskPriority);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // KARTU 1: Header & Judul Utama
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppTheme.dividerColor),
              boxShadow: <BoxShadow>[
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8.0, offset: const Offset(0.0, 2.0)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: AppTheme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: Text(
                        task.ticketNumber?.toString() ?? 'NO-ID',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary, fontSize: 12.0),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        taskStatus.toUpperCase(),
                        style: TextStyle(color: statusColor, fontSize: 10.0, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                Text(
                  task.title?.toString() ?? 'No Title',
                  style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold, color: AppTheme.textPrimary, height: 1.3),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20.0),
          _buildSectionTitle('TASK INFORMATION'),
          const SizedBox(height: 12.0),
          
          // KARTU 2: Informasi Detail (Grid Layout)
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _buildGridInfo(Icons.flag_outlined, 'Priority', taskPriority, valueColor: priorityColor)),
                    Expanded(child: _buildGridInfo(Icons.calendar_today_outlined, 'Scheduled', task.scheduledAt?.toString() ?? 'ASAP')),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Divider(height: 1.0, color: AppTheme.dividerColor),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _buildGridInfo(Icons.timer_outlined, 'SLA Due', task.slaDueAt?.toString() ?? '-')),
                    Expanded(child: _buildGridInfo(Icons.category_outlined, 'Category', 'General')), // Placeholder Kategori
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20.0),
          _buildSectionTitle('LOCATION & CONTACT'),
          const SizedBox(height: 12.0),

          // KARTU 3: Lokasi & Penghuni
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Column(
              children: <Widget>[
                _buildListInfo(Icons.location_on_outlined, 'Location', task.resident?.unit?.toString() ?? 'General Area'),
                const Padding(
                  padding: EdgeInsets.only(left: 36.0, top: 12.0, bottom: 12.0),
                  child: Divider(height: 1.0, color: AppTheme.dividerColor),
                ),
                _buildListInfo(Icons.person_outline, 'Resident', task.resident?.name?.toString() ?? 'Tidak ada data penghuni'),
              ],
            ),
          ),

          const SizedBox(height: 20.0),
          _buildSectionTitle('DESCRIPTION'),
          const SizedBox(height: 12.0),

          // KARTU 4: Deskripsi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Text(
              task.description?.toString() ?? 'Tidak ada deskripsi lebih lanjut untuk tugas ini.',
              style: const TextStyle(fontSize: 14.0, color: AppTheme.textSecondary, height: 1.6),
            ),
          ),
          
          const SizedBox(height: 32.0), // Ruang ekstra di bawah scroll
        ],
      ),
    );
  }

  String _getActionLabel(String status) {
    final s = status.toLowerCase();
    if (s == 'on the way' || s == 'in progress') {
      return 'Lanjutkan Aktivitas';
    } else if (s == 'assigned' || s == 'new') {
      return 'On The Way';
    }
    return 'Proses Tugas'; // Fallback yang lebih aman
  }

  // UPDATE LOGIKA: Pastikan 'submitted' masuk ke dalam daftar yang menyembunyikan Action Button
  Widget _buildBottomAction(String taskStatus) {
    final normalized = taskStatus.toLowerCase();
    
    if (normalized == 'completed' || normalized == 'cancelled' || normalized == 'submitted') {
      return const SizedBox.shrink(); // Tombol akan hilang sepenuhnya dari layar
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isActionLoading ? null : _handleOnTheWay,
            icon: _isActionLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.local_shipping_outlined),
            label: Text(_isActionLoading ? 'Memproses...' : _getActionLabel(taskStatus)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.statusBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.bold,
        color: AppTheme.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildGridInfo(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18.0, color: AppTheme.textSecondary.withOpacity(0.7)),
        const SizedBox(width: 8.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: const TextStyle(fontSize: 11.0, color: AppTheme.textSecondary)),
              const SizedBox(height: 4.0),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.0, 
                  fontWeight: FontWeight.w600, 
                  color: valueColor ?? AppTheme.textPrimary
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListInfo(IconData icon, String label, String value) {
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: AppTheme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Icon(icon, size: 20.0, color: AppTheme.primaryColor),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: const TextStyle(fontSize: 11.0, color: AppTheme.textSecondary)),
              const SizedBox(height: 2.0),
              Text(value, style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }
}