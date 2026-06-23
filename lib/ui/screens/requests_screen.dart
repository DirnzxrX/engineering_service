import 'package:flutter/material.dart';
import '../../core/theme.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All (32)', 'New (12)', 'In Progress (8)', 'Completed (12)'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          onPressed: () {},
        ),
        title: const Text(
          'All Requests',
          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined, color: Colors.white, size: 20),
            onPressed: () {},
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
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                _buildRequestItem(
                  status: 'New',
                  statusColor: AppTheme.accentColor,
                  title: 'Electrical Panel Inspection',
                  reqId: 'REQ-250607-010',
                  location: 'Main Electrical Room',
                  assignedBy: 'Admin',
                  priority: 'High',
                  priorityColor: AppTheme.statusRed,
                  time: 'Today, 09:00',
                ),
                const SizedBox(height: 16),
                _buildRequestItem(
                  status: 'In Progress',
                  statusColor: AppTheme.statusBlue,
                  title: 'AC Not Cooling',
                  reqId: 'REQ-250607-001',
                  location: 'Unit A-1808 - Living Room',
                  assignedBy: 'Admin',
                  priority: 'High',
                  priorityColor: AppTheme.statusRed,
                  time: 'Today, 10:15',
                  progress: 0.6,
                ),
                const SizedBox(height: 16),
                _buildRequestItem(
                  status: 'In Progress',
                  statusColor: AppTheme.statusBlue,
                  title: 'Water Leakage',
                  reqId: 'REQ-250607-002',
                  location: 'Unit A-1808 - Bathroom',
                  assignedBy: 'Admin',
                  priority: 'Medium',
                  priorityColor: AppTheme.statusYellow,
                  time: 'Today, 11:30',
                  progress: 0.3,
                ),
                const SizedBox(height: 16),
                _buildRequestItem(
                  status: 'Pending Approval',
                  statusColor: AppTheme.statusPurple,
                  title: 'Lighting Installation',
                  reqId: 'REQ-250607-003',
                  location: 'Corridor Area - Floor 18',
                  assignedBy: 'Admin',
                  priority: 'Low',
                  priorityColor: AppTheme.statusGreen,
                  time: 'Yesterday, 15:00',
                  progress: 0.8,
                ),
              ],
            ),
          ),
        ],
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
          decoration: InputDecoration(
            hintText: 'Search requests...',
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
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedFilterIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilterIndex = index;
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
                _filters[index],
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
          // Row Status Tag & Priority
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
          // Row Title & Time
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
          // Row Location
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(location, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          // Assigned by
          Text(
            'Assigned by $assignedBy',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
          // Progress Bar (Jika ada progress)
          if (progress != null) ...[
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