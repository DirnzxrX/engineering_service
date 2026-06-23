import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'activity_detail_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
        title: const Text('Maintenance Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () {},
          ),
        ],
      ),
      // PERBAIKAN: Masukkan konten ke dalam 'body' dan panggil Tab-nya
      body: Column(
        children: [
          _buildToggleTab(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildSectionTitle('TODAY'),
                const SizedBox(height: 16),
                _buildScheduleItem(
                  context: context,
                  timeStart: '09:00',
                  timeEnd: '11:00',
                  title: 'Electrical Panel Inspection',
                  location: 'Main Electrical Room',
                  team: 'Team A',
                  status: 'In Progress',
                  statusColor: AppTheme.statusGreen,
                ),
                const SizedBox(height: 20),
                _buildScheduleItem(
                  context: context,
                  timeStart: '13:00',
                  timeEnd: '15:00',
                  title: 'AC Preventive Maintenance',
                  location: 'Tower A - All Unit',
                  team: 'Team B',
                  status: 'Scheduled',
                  statusColor: AppTheme.statusBlue,
                ),
                const SizedBox(height: 32),
                _buildSectionTitle('TOMORROW'),
                const SizedBox(height: 16),
                _buildScheduleItem(
                  context: context,
                  timeStart: '09:00',
                  timeEnd: '11:00',
                  title: 'Water Pump Maintenance',
                  location: 'Pump Room',
                  team: 'Team A',
                  status: 'Scheduled',
                  statusColor: AppTheme.statusBlue,
                ),
                const SizedBox(height: 20),
                _buildScheduleItem(
                  context: context,
                  timeStart: '14:00',
                  timeEnd: '16:00',
                  title: 'Fire Alarm System Test',
                  location: 'Tower A - Floor 18',
                  team: 'Team C',
                  status: 'Scheduled',
                  statusColor: AppTheme.statusBlue,
                ),
                const SizedBox(height: 32),
                _buildSectionTitle('THIS WEEK'),
                const SizedBox(height: 16),
                _buildScheduleItem(
                  context: context,
                  timeStart: '12 Jun\n09:00',
                  timeEnd: '',
                  title: 'Lift Maintenance',
                  location: 'Lift Lobby - Tower A',
                  team: 'Team B',
                  status: 'Scheduled',
                  statusColor: AppTheme.statusBlue,
                ),
                const SizedBox(height: 20),
                _buildScheduleItem(
                  context: context,
                  timeStart: '13 Jun\n10:00',
                  timeEnd: '',
                  title: 'Generator Maintenance',
                  location: 'Rooftop',
                  team: 'Team A',
                  status: 'Scheduled',
                  statusColor: AppTheme.statusBlue,
                ),
              ],
            ),
          ),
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

  Widget _buildScheduleItem({
    required BuildContext context,
    required String timeStart,
    required String timeEnd,
    required String title,
    required String location,
    required String team,
    required String status,
    required Color statusColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kolom Waktu
        SizedBox(
          width: 50,
          child: Column(
            children: [
              Text(
                timeStart,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              if (timeEnd.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  timeEnd,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              ]
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Garis Timeline
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppTheme.accentColor,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 1,
              height: 100,
              color: AppTheme.dividerColor,
            ),
          ],
        ),
        const SizedBox(width: 12),
        // Kolom Detail Card
        Expanded(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ActivityDetailScreen(
                    title: title,
                    reqId: 'SCH-250607-${DateTime.now().millisecond}',
                    location: location,
                    status: status,
                    statusColor: statusColor,
                    priority: 'Medium',
                    priorityColor: AppTheme.statusYellow,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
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
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(location, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(team, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 12),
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
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}