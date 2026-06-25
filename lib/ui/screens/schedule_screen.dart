import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme.dart';
import '../../data/api_service.dart';
import 'task_detail_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<ServiceRequest> _tasks = [];

  @override
  void initState() {
    super.initState();
    _fetchSchedule();
  }

  Future<void> _fetchSchedule() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Sesi tidak valid. Silakan login kembali.';
          _isLoading = false;
        });
        return;
      }

      final apiService = ApiService();
      final response = await apiService.getServiceRequests(token);

      if (!mounted) return;

      if (response.success && response.data != null) {
        setState(() {
          _tasks = response.data!..sort(_sortBySchedule);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan sistem atau jaringan.';
        _isLoading = false;
      });
    }
  }

  int _sortBySchedule(ServiceRequest a, ServiceRequest b) {
    final aDate = DateTime.tryParse(a.scheduledAt ?? '') ?? DateTime(9999);
    final bDate = DateTime.tryParse(b.scheduledAt ?? '') ?? DateTime(9999);
    return aDate.compareTo(bDate);
  }

  Map<String, List<ServiceRequest>> _groupTasks() {
    final grouped = <String, List<ServiceRequest>>{};
    for (final task in _tasks) {
      final label = _getSectionLabel(task.scheduledAt);
      grouped.putIfAbsent(label, () => []);
      grouped[label]!.add(task);
    }
    return grouped;
  }

  String _getSectionLabel(String? scheduledAt) {
    final scheduledDate = DateTime.tryParse(scheduledAt ?? '');
    if (scheduledDate == null) return 'Unscheduled';

    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final tomorrow = DateUtils.dateOnly(now.add(const Duration(days: 1)));
    final taskDay = DateUtils.dateOnly(scheduledDate);

    if (DateUtils.isSameDay(taskDay, today)) {
      return 'TODAY';
    }
    if (DateUtils.isSameDay(taskDay, tomorrow)) {
      return 'TOMORROW';
    }

    final difference = taskDay.difference(today).inDays;
    if (difference > 1 && difference <= 7) {
      return 'THIS WEEK';
    }

    return 'LATER';
  }

  String _formatScheduleLabel(String? scheduledAt) {
    final parsed = DateTime.tryParse(scheduledAt ?? '');
    if (parsed == null) return 'ASAP';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    final day = parsed.day.toString().padLeft(2, '0');
    final month = months[parsed.month - 1];
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '$day $month\n$hour:$minute';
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

  void _openTask(ServiceRequest task) {
    if (task.id == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(ticketId: task.id!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        title: const Text(
          'Schedule',
          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
            onPressed: _fetchSchedule,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildToggleTab(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppTheme.statusRed),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchSchedule,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    if (_tasks.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada tugas yang dijadwalkan.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    final grouped = _groupTasks();
    final sectionOrder = ['TODAY', 'TOMORROW', 'THIS WEEK', 'LATER', 'Unscheduled'];

    return RefreshIndicator(
      onRefresh: _fetchSchedule,
      color: AppTheme.primaryColor,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final section in sectionOrder)
            if (grouped[section] != null && grouped[section]!.isNotEmpty) ...[
              _buildSectionTitle(section),
              const SizedBox(height: 16),
              ...grouped[section]!.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildScheduleCard(task),
                ),
              ),
              const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }

  Widget _buildToggleTab() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppTheme.dividerColor, width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppTheme.accentColor, width: 2),
                  ),
                ),
                child: const Text(
                  'Upcoming',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(bottom: 12),
                child: const Text(
                  'Calendar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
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

  Widget _buildScheduleCard(ServiceRequest task) {
    final status = task.status ?? 'New';
    final priority = task.priority ?? 'Low';
    final location = task.resident?.unit ?? 'General Area';

    return InkWell(
      onTap: () => _openTask(task),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: AppTheme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _formatScheduleLabel(task.scheduledAt),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          task.title ?? 'No Title',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      Text(
                        priority,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _getPriorityColor(task.priority),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.ticketNumber ?? '-',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: _getStatusColor(status).withOpacity(0.5)),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: _getStatusColor(status),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
