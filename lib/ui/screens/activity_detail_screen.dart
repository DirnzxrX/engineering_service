import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // Tambahan wajib untuk kIsWeb
import 'dart:io'; // Tambahan wajib untuk membaca File dari path di Mobile

import '../../core/theme.dart';
import '../../data/api_service.dart';

enum ActivityPhase {
  onTheWay,
  inProgress,
  readyToSubmit,
  submitted,
}

class ActivityDetailScreen extends StatefulWidget {
  final int ticketId;
  final String title;
  final String reqId;
  final String location;
  final String status;
  final Color statusColor;
  final String priority;
  final Color priorityColor;

  const ActivityDetailScreen({
    super.key,
    required this.ticketId,
    required this.title,
    required this.reqId,
    required this.location,
    required this.status,
    required this.statusColor,
    required this.priority,
    required this.priorityColor,
  });

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  ActivityPhase _phase = ActivityPhase.onTheWay;
  PlatformFile? _beforePhoto;
  PlatformFile? _afterPhoto;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _phase = _initialPhaseFromStatus(widget.status);
  }

  ActivityPhase _initialPhaseFromStatus(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('completed')) return ActivityPhase.submitted;
    if (normalized.contains('in progress')) return ActivityPhase.inProgress;
    if (normalized.contains('on the way')) return ActivityPhase.onTheWay;
    return ActivityPhase.onTheWay;
  }

  Future<void> _pickPhoto({required bool isBefore}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      // KRITIS: Hanya load bytes di RAM jika di Web, untuk menghindari OOM di Mobile!
      withData: kIsWeb, 
    );

    if (!mounted || result == null || result.files.isEmpty) return;

    setState(() {
      if (isBefore) {
        _beforePhoto = result.files.single;
      } else {
        _afterPhoto = result.files.single;
        if (_phase == ActivityPhase.inProgress) {
          _phase = ActivityPhase.readyToSubmit;
        }
      }
    });
  }

  void _showSnack(String message, {Color background = AppTheme.statusRed}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: background),
    );
  }

  // ====================================================================
  // UPDATE: Fungsi ini sekarang terhubung ke API backend yang adaptif
  // ====================================================================
  Future<void> _handlePrimaryAction() async {
    if (_isProcessing) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      _showSnack('Sesi telah habis, silakan login kembali.');
      return;
    }

    final apiService = ApiService();

    switch (_phase) {
      case ActivityPhase.onTheWay:
        // Validasi Cerdas Lintas Platform
        if (_beforePhoto == null || (kIsWeb && _beforePhoto!.bytes == null) || (!kIsWeb && _beforePhoto!.path == null)) {
          _showSnack('Wajib upload foto before terlebih dahulu.');
          return;
        }
        
        setState(() { _isProcessing = true; });

        final response = await apiService.startServiceRequest(
          token: token,
          ticketId: widget.ticketId,
          // Mapping PlatformFile ke AppFile untuk dikirim ke API
          beforePhotos: [
            AppFile(
              name: _beforePhoto!.name,
              // Cegah akses pemanggilan properti .path saat di Web secara absolut
              path: kIsWeb ? null : _beforePhoto!.path,
              bytes: _beforePhoto!.bytes,
            )
          ],
        );

        if (!mounted) return;
        setState(() { _isProcessing = false; });

        if (response.success) {
          setState(() { _phase = ActivityPhase.inProgress; });
          _showSnack('Tugas dimulai. Status berubah menjadi Dalam Pengerjaan.', background: AppTheme.statusGreen);
        } else {
          _showSnack(response.message);
        }
        return;

      case ActivityPhase.inProgress:
        if (_afterPhoto == null) {
          await _pickPhoto(isBefore: false);
          return;
        }
        setState(() { _phase = ActivityPhase.readyToSubmit; });
        return;

      case ActivityPhase.readyToSubmit:
        // Validasi Cerdas Lintas Platform
        if (_afterPhoto == null || (kIsWeb && _afterPhoto!.bytes == null) || (!kIsWeb && _afterPhoto!.path == null)) {
          _showSnack('Wajib upload foto after terlebih dahulu.');
          return;
        }

        setState(() { _isProcessing = true; });

        final response = await apiService.completeServiceRequest(
          token: token,
          ticketId: widget.ticketId,
          completionNotes: 'Pekerjaan selesai dikerjakan.', 
          // Mapping PlatformFile ke AppFile
          afterPhotos: [
            AppFile(
              name: _afterPhoto!.name,
              // Cegah akses pemanggilan properti .path saat di Web secara absolut
              path: kIsWeb ? null : _afterPhoto!.path,
              bytes: _afterPhoto!.bytes,
            )
          ],
        );

        if (!mounted) return;
        setState(() { _isProcessing = false; });

        if (response.success) {
          setState(() { _phase = ActivityPhase.submitted; });
          _showSnack('Task berhasil disubmit dan selesai.', background: AppTheme.statusGreen);

          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            Navigator.pop(context, true);
          }
        } else {
          _showSnack(response.message);
        }
        return;

      case ActivityPhase.submitted:
        return;
    }
  }

  String _phaseLabel() {
    switch (_phase) {
      case ActivityPhase.onTheWay:
        return 'On The Way';
      case ActivityPhase.inProgress:
        return 'Dalam Pengerjaan';
      case ActivityPhase.readyToSubmit:
        return 'Siap Submit';
      case ActivityPhase.submitted:
        return 'Submitted';
    }
  }

  String _primaryButtonLabel() {
    switch (_phase) {
      case ActivityPhase.onTheWay:
        return 'Mulai';
      case ActivityPhase.inProgress:
        return _afterPhoto == null ? 'Pilih Foto After' : 'Submit';
      case ActivityPhase.readyToSubmit:
        return 'Submit';
      case ActivityPhase.submitted:
        return 'Submitted';
    }
  }

  bool _isPrimaryButtonEnabled() {
    if (_isProcessing || _phase == ActivityPhase.submitted) return false;

    switch (_phase) {
      case ActivityPhase.onTheWay:
        return _beforePhoto != null;
      case ActivityPhase.inProgress:
        return true;
      case ActivityPhase.readyToSubmit:
        return _afterPhoto != null;
      case ActivityPhase.submitted:
        return false;
    }
  }

  Widget _buildStatusChip(String label, Color color, {bool active = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? color.withOpacity(0.12) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(active ? 0.5 : 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPhotoCard({
    required String label,
    required String hint,
    required bool isBefore,
    required bool enabled,
    PlatformFile? selectedFile,
  }) {
    final borderColor = enabled ? AppTheme.primaryColor : AppTheme.dividerColor;

    return InkWell(
      onTap: enabled ? () => _pickPhoto(isBefore: isBefore) : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  enabled ? 'Wajib' : 'Terkunci',
                  style: TextStyle(
                    color: enabled ? AppTheme.statusRed : AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            
            // PERBAIKAN LOGIKA RENDER WEB VS MOBILE DI SINI:
            if (selectedFile != null && ((kIsWeb && selectedFile.bytes != null) || (!kIsWeb && selectedFile.path != null)))
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: kIsWeb
                    ? Image.memory(
                        selectedFile.bytes!,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Image.file(
                        File(selectedFile.path!), // Gunakan Image.file khusus untuk Mobile
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              )
            else // Jika file belum dipilih, tampilkan placeholder
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      enabled ? Icons.camera_alt_outlined : Icons.lock_outline,
                      color: enabled ? AppTheme.primaryColor : AppTheme.textSecondary,
                      size: 30,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      selectedFile?.name ?? hint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Text(
              enabled
                  ? 'Tap untuk pilih foto dari perangkat.'
                  : 'Foto ini baru bisa dipilih setelah tahap sebelumnya selesai.',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    final isOnTheWay = _phase == ActivityPhase.onTheWay;
    final isWorking = _phase == ActivityPhase.inProgress || _phase == ActivityPhase.readyToSubmit;
    final isSubmitted = _phase == ActivityPhase.submitted;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        children: [
          _buildTimelineItem(
            title: 'On The Way',
            subtitle: 'Menuju lokasi tugas',
            isActive: isOnTheWay,
            isDone: isWorking || isSubmitted,
          ),
          _buildTimelineItem(
            title: 'Mulai',
            subtitle: 'Wajib kirim foto before',
            isActive: _phase == ActivityPhase.inProgress,
            isDone: isWorking || isSubmitted,
          ),
          _buildTimelineItem(
            title: 'Dalam Pengerjaan',
            subtitle: 'Tugas sedang dikerjakan',
            isActive: isWorking,
            isDone: isSubmitted,
          ),
          _buildTimelineItem(
            title: 'Submit',
            subtitle: 'Wajib kirim foto after',
            isActive: _phase == ActivityPhase.readyToSubmit,
            isDone: isSubmitted,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isDone,
    bool isLast = false,
  }) {
    final color = isDone || isActive ? AppTheme.statusBlue : AppTheme.dividerColor;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone || isActive ? AppTheme.statusBlue : Colors.white,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : isActive
                          ? const Icon(Icons.radio_button_checked, size: 12, color: Colors.white)
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: color,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDone || isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              _buildStatusChip(_phaseLabel(), AppTheme.statusBlue, active: true),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.reqId,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 15, color: AppTheme.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.location,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    if (_phase == ActivityPhase.submitted) {
      return const SizedBox.shrink();
    }

    final label = _primaryButtonLabel();
    final enabled = _isPrimaryButtonEnabled();

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.dividerColor)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: enabled && !_isProcessing ? _handlePrimaryAction : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.45),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isProcessing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final beforeEnabled = _phase == ActivityPhase.onTheWay;
    final afterEnabled = _phase == ActivityPhase.inProgress || _phase == ActivityPhase.readyToSubmit;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Activity Detail',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: _buildActionButton(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSectionTitle('TRACKING STATUS'),
            const SizedBox(height: 12),
            _buildTimeline(),
            const SizedBox(height: 20),
            _buildSectionTitle('PHOTOS'),
            const SizedBox(height: 12),
            _buildPhotoCard(
              label: 'Before Photo',
              hint: 'Upload before photo',
              isBefore: true,
              enabled: beforeEnabled,
              selectedFile: _beforePhoto,
            ),
            const SizedBox(height: 16),
            _buildPhotoCard(
              label: 'After Photo',
              hint: 'Upload after photo',
              isBefore: false,
              enabled: afterEnabled,
              selectedFile: _afterPhoto,
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.statusBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Flow kerja',
                    style: TextStyle(
                      color: AppTheme.statusBlue.withOpacity(0.9),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1. Upload foto before lalu tekan Mulai.\n2. Setelah pekerjaan selesai, upload foto after.\n3. Tekan Submit untuk menyelesaikan task.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
}