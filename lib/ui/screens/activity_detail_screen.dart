import 'package:flutter/material.dart';
import '../../core/theme.dart';

class ActivityDetailScreen extends StatelessWidget {
  final String title;
  final String reqId;
  final String location;
  final String status;
  final Color statusColor;
  final String priority;
  final Color priorityColor;

  const ActivityDetailScreen({
    super.key,
    required this.title,
    required this.reqId,
    required this.location,
    required this.status,
    required this.statusColor,
    required this.priority,
    required this.priorityColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 32),
            
            _buildSectionTitle('TRACKING STATUS'),
            const SizedBox(height: 16),
            _buildTrackingStatusCard(),
            const SizedBox(height: 32),
            
            _buildSectionTitle('PHOTOS'),
            const SizedBox(height: 16),
            _buildPhotosSection(),
            const SizedBox(height: 24),
            
            _buildEstimatedArrivalBanner(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gambar Task + Badge Status
        Stack(
          children: [
            Container(
              width: 100,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: const Icon(Icons.ac_unit, size: 32, color: Colors.grey),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        
        // Info Text
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$reqId • 7 Jun 2026, 10:15 AM',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textPrimary),
                  const SizedBox(width: 4),
                  Text(
                    location,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text('Status: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  Text(
                    status,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTimelineStep(
            isFirst: true,
            isLast: false,
            isCompleted: true,
            isCurrent: false,
            title: 'Request Submitted',
            subtitle: '7 Jun 2026, 10:15 AM',
          ),
          _buildTimelineStep(
            isFirst: false,
            isLast: false,
            isCompleted: true,
            isCurrent: false,
            title: 'Assigned',
            subtitle: '7 Jun 2026, 10:20 AM',
            trailingTitle: 'Team A',
          ),
          _buildTimelineStep(
            isFirst: false,
            isLast: false,
            isCompleted: false,
            isCurrent: true,
            title: 'On The Way',
            subtitle: '7 Jun 2026, 10:30 AM',
            trailingTitle: 'Technician',
            trailingSubtitle: 'Budi Santoso',
            trailingIcon: Icons.phone_in_talk_outlined,
          ),
          _buildTimelineStep(
            isFirst: false,
            isLast: false,
            isCompleted: false,
            isCurrent: false,
            title: 'Working',
            subtitle: 'Estimated: 10:45 AM',
          ),
          _buildTimelineStep(
            isFirst: false,
            isLast: true,
            isCompleted: false,
            isCurrent: false,
            title: 'Completed',
            subtitle: 'Waiting for completion',
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required bool isFirst,
    required bool isLast,
    required bool isCompleted,
    required bool isCurrent,
    required String title,
    required String subtitle,
    String? trailingTitle,
    String? trailingSubtitle,
    IconData? trailingIcon,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Indicator
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted || isCurrent ? AppTheme.statusBlue : Colors.white,
                    border: Border.all(
                      color: isCompleted || isCurrent ? AppTheme.statusBlue : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : isCurrent
                          ? Center(
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted || isCurrent ? AppTheme.statusBlue : Colors.grey.shade200,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isCompleted || isCurrent ? AppTheme.textPrimary : AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (trailingTitle != null || trailingSubtitle != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (trailingTitle != null)
                          Text(
                            trailingTitle,
                            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                          ),
                        if (trailingSubtitle != null)
                          Row(
                            children: [
                              Text(
                                trailingSubtitle,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              if (trailingIcon != null) ...[
                                const SizedBox(width: 4),
                                Icon(trailingIcon, size: 16),
                              ]
                            ],
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosSection() {
    return Row(
      children: [
        Expanded(child: _buildPhotoUploadBox('Before', 'Take or upload before photo')),
        const SizedBox(width: 16),
        Expanded(child: _buildPhotoUploadBox('After', 'Take or upload after photo')),
      ],
    );
  }

  Widget _buildPhotoUploadBox(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            // Menggunakan border dengan opacity untuk memberikan kesan dashed/upload box
            border: Border.all(color: AppTheme.textSecondary.withOpacity(0.3), style: BorderStyle.solid),
          ),
          child: Center(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.camera_alt_outlined, color: AppTheme.statusBlue, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Upload Photo',
                      style: TextStyle(
                        color: AppTheme.statusBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEstimatedArrivalBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.statusBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_shipping_outlined,
            color: AppTheme.statusBlue,
            size: 32,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimated Arrival',
                style: TextStyle(
                  color: AppTheme.statusBlue.withOpacity(0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '15 Minutes',
                style: TextStyle(
                  color: AppTheme.statusBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}