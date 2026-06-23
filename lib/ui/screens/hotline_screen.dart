import 'package:flutter/material.dart';
import '../../core/theme.dart';

class HotlineScreen extends StatelessWidget {
  const HotlineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
        title: const Text('Engineering Hotline'),
      ),
      body: SingleChildScrollView(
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
            _buildHotlineItem(
              icon: Icons.person_outline,
              iconColor: AppTheme.primaryColor,
              iconBgColor: AppTheme.primaryColor.withOpacity(0.1),
              title: 'Engineering Admin',
              phone: '0812 - 3456 - 7890',
              availability: '24/7 Available',
            ),
            const SizedBox(height: 12),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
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
              onPressed: () {},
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
            onPressed: () {},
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