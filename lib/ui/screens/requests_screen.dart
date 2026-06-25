import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Sesuaikan kembali path import di bawah ini dengan struktur folder Anda
import '../../core/theme.dart';
import '../../../data/api_service.dart';
import 'task_detail_screen.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Data mentah dari API
  List<ServiceRequest> _allRequests = [];
  // Data yang sudah difilter untuk ditampilkan
  List<ServiceRequest> _filteredRequests = [];

  int _selectedFilterIndex = 0;
  String _searchQuery = '';

  // Kategori filter dasar
  final List<String> _filterCategories = ['All', 'New', 'In Progress', 'Completed'];

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        final apiService = ApiService();
        final response = await apiService.getServiceRequests(token);

        if (response.success && response.data != null && mounted) {
          setState(() {
            _allRequests = response.data!;
            _applyFilters(); // Terapkan filter awal ("All")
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

  // Fungsi untuk memfilter data berdasarkan Status & Pencarian (Search)
  void _applyFilters() {
    final String selectedStatus = _filterCategories[_selectedFilterIndex];
    
    setState(() {
      _filteredRequests = _allRequests.where((request) {
        // 1. Filter Status
        bool matchesStatus = false;
        final String reqStatus = request.status?.toLowerCase() ?? '';
        
        if (selectedStatus == 'All') {
          matchesStatus = true;
        } else if (selectedStatus == 'New') {
          matchesStatus = reqStatus == 'new' || reqStatus == 'submitted' || reqStatus == 'assigned';
        } else if (selectedStatus == 'In Progress') {
          matchesStatus = reqStatus == 'in progress' || reqStatus == 'on the way';
        } else if (selectedStatus == 'Completed') {
          matchesStatus = reqStatus == 'completed';
        }

        // 2. Filter Search Text
        bool matchesSearch = true;
        if (_searchQuery.isNotEmpty) {
          final title = request.title?.toLowerCase() ?? '';
          final ticketNo = request.ticketNumber?.toLowerCase() ?? '';
          final q = _searchQuery.toLowerCase();
          matchesSearch = title.contains(q) || ticketNo.contains(q);
        }

        return matchesStatus && matchesSearch;
      }).toList();
    });
  }

  // Fungsi untuk mendapatkan label filter beserta jumlah datanya (misal: "All (12)")
  String _getFilterLabelWithCount(int index) {
    final String category = _filterCategories[index];
    int count = 0;

    if (category == 'All') {
      count = _allRequests.length;
    } else if (category == 'New') {
      count = _allRequests.where((r) => ['new', 'submitted', 'assigned'].contains(r.status?.toLowerCase())).length;
    } else if (category == 'In Progress') {
      count = _allRequests.where((r) => ['in progress', 'on the way'].contains(r.status?.toLowerCase())).length;
    } else if (category == 'Completed') {
      count = _allRequests.where((r) => r.status?.toLowerCase() == 'completed').length;
    }

    return '$category ($count)';
  }

  // Helper Warna Prioritas
  Color _getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'high':
      case 'emergency': return AppTheme.statusRed;
      case 'medium': return AppTheme.statusYellow;
      case 'low': return AppTheme.statusGreen;
      default: return AppTheme.textSecondary;
    }
  }

  // Helper Warna Status
  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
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
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'All Task',
          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined, color: Colors.white, size: 20),
            onPressed: () {
              // TODO: Bisa memunculkan bottom sheet filter tambahan nanti
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height: 16),
                _buildFilters(),
              ],
            ),
          ),
          Expanded(
            child: _buildListContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildListContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppTheme.statusRed),
            const SizedBox(height: 16),
            Text(_errorMessage!, style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchRequests,
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (_filteredRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: AppTheme.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty 
                ? 'Tidak ada tiket yang sesuai pencarian.' 
                : 'Belum ada tiket untuk kategori ini.',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchRequests,
      color: AppTheme.primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: _filteredRequests.length,
        itemBuilder: (context, index) {
          final request = _filteredRequests[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: GestureDetector(
              onTap: request.id == null
                  ? null
                  : () async {
                      // Tunggu sampai halaman TaskDetailScreen ditutup (di-pop)
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailScreen(ticketId: request.id!),
                        ),
                      );
                      // Setelah kembali ke halaman ini, otomatis ambil data terbaru dari server
                      if (mounted) {
                        _fetchRequests();
                      }
                    },
              child: _buildRequestItem(
                status: request.status ?? 'New',
                statusColor: _getStatusColor(request.status),
                title: request.title ?? 'No Title',
                reqId: request.ticketNumber ?? '-',
                location: request.resident?.unit ?? 'General Area',
                assignedBy: 'System / Admin', 
                priority: request.priority ?? 'Low',
                priorityColor: _getPriorityColor(request.priority),
                time: request.scheduledAt != null ? 'Sched: ${request.scheduledAt}' : 'ASAP',
                progress: (request.status?.toLowerCase() == 'in progress') ? 0.5 : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: TextField(
          onChanged: (value) {
            _searchQuery = value;
            _applyFilters();
          },
          decoration: InputDecoration(
            hintText: 'Search by title or ID...',
            hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary, size: 20),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 30,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filterCategories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedFilterIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilterIndex = index;
                _applyFilters(); 
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? AppTheme.accentColor : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                _getFilterLabelWithCount(index), 
                style: TextStyle(
                  color: isSelected ? AppTheme.accentColor : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestItem({
    required String status,
    required Color statusColor,
    required String title,
    required String reqId,
    required String location,
    required String assignedBy,
    required String priority,
    required Color priorityColor,
    required String time,
    double? progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              Row(
                children: [
                  Text(priority, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  CircleAvatar(radius: 3, backgroundColor: priorityColor),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              Text(time, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 4),
          Text(reqId, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(location, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Assigned by $assignedBy',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
          if (progress != null && progress > 0) ...[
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
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            )
          ]
        ],
      ),
    );
  }
}