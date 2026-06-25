import 'dart:convert';
import 'dart:typed_data'; // Tambahan wajib untuk Uint8List (Bytes)
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:http/http.dart' as http;

// =====================================================================
// 0. Class Helper untuk Penanganan File Lintas Platform (Web & Mobile)
// =====================================================================
class AppFile {
  final String name;
  final String? path;       // Akan terisi di Mobile/Desktop
  final Uint8List? bytes;   // Akan terisi di Web

  AppFile({required this.name, this.path, this.bytes});
}

// =====================================================================
// 1. Class Wrapper untuk menangani status Sukses / Gagal
// =====================================================================
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });
}

// =====================================================================
// 2. Model/Class untuk menampung data Hotline
// =====================================================================
class HotlineResponse {
  final String? name;
  final String? phone;
  final String? note;

  HotlineResponse({this.name, this.phone, this.note});

  factory HotlineResponse.fromJson(Map<String, dynamic> json) {
    return HotlineResponse(
      name: json['name']?.toString(),
      phone: json['phone']?.toString(),
      note: json['note']?.toString(),
    );
  }
}

// =====================================================================
// 3. Model untuk Profil Technician
// =====================================================================
class TechnicianProfile {
  final String? profilePhotoUrl;
  final String? notificationEnabled;
  final String? skills;
  final String? certifications;

  TechnicianProfile({
    this.profilePhotoUrl,
    this.notificationEnabled,
    this.skills,
    this.certifications,
  });

  factory TechnicianProfile.fromJson(Map<String, dynamic> json) {
    return TechnicianProfile(
      profilePhotoUrl: json['profile_photo_url']?.toString(),
      notificationEnabled: json['notification_enabled']?.toString(),
      skills: json['skills']?.toString(),
      certifications: json['certifications']?.toString(),
    );
  }
}

class TechnicianMeResponse {
  final int? id;
  final String? name;
  final String? email;
  final String? mobileNo;
  final String? username;
  final bool? isActive;
  final String? role;
  final List<String>? teams;
  final TechnicianProfile? profile;

  TechnicianMeResponse({
    this.id,
    this.name,
    this.email,
    this.mobileNo,
    this.username,
    this.isActive,
    this.role,
    this.teams,
    this.profile,
  });

  factory TechnicianMeResponse.fromJson(Map<String, dynamic> json) {
    return TechnicianMeResponse(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      mobileNo: json['mobile_no']?.toString(),
      username: json['username']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 'true',
      role: json['role']?.toString(),
      teams: (json['teams'] as List<dynamic>?)?.map((e) {
        if (e is Map && e.containsKey('name')) {
          return e['name'].toString();
        }
        return e.toString();
      }).toList(),
      profile: json['profile'] != null ? TechnicianProfile.fromJson(json['profile']) : null,
    );
  }
}

// =====================================================================
// 4. Model/Class untuk Service Requests (Daftar & Detail Tugas)
// =====================================================================
class ResidentInfo {
  final int? id;
  final String? name;
  final String? unit;

  ResidentInfo({this.id, this.name, this.unit});

  factory ResidentInfo.fromJson(Map<String, dynamic> json) {
    return ResidentInfo(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString(),
      unit: json['unit']?.toString(),
    );
  }
}

class ServiceRequest {
  final int? id;
  final String? ticketNumber;
  final String? title;
  final String? description;
  final String? priority;
  final String? status;
  final String? scheduledAt;
  final String? slaDueAt;
  final ResidentInfo? resident;

  ServiceRequest({
    this.id,
    this.ticketNumber,
    this.title,
    this.description,
    this.priority,
    this.status,
    this.scheduledAt,
    this.slaDueAt,
    this.resident,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      ticketNumber: json['ticket_number']?.toString(),
      title: json['title']?.toString(),
      description: json['description']?.toString(),
      priority: json['priority']?.toString(),
      status: json['status']?.toString(),
      scheduledAt: json['scheduled_at']?.toString(),
      slaDueAt: json['sla_due_at']?.toString(),
      resident: json['resident'] != null ? ResidentInfo.fromJson(json['resident']) : null,
    );
  }
}

// =====================================================================
// 5. Class ApiService utama
// =====================================================================
class ApiService {
  static const String baseUrl = 'https://airaai.my.id/admin/api';

  // --- Fungsi Bantuan Parse Error Lintas Method ---
  String _extractErrorMessage(http.Response response) {
    try {
      final errorData = json.decode(response.body);
      String errorMessage = errorData['message'] ?? 'Terjadi kesalahan validasi.';
      if (errorData['errors'] != null && errorData['errors'] is Map) {
        final Map errors = errorData['errors'];
        if (errors.isNotEmpty) {
          final firstErrorKey = errors.keys.first;
          errorMessage = errors[firstErrorKey][0].toString(); 
        }
      }
      return errorMessage;
    } catch (e) {
      return 'Terjadi kesalahan sistem (${response.statusCode}).';
    }
  }

  // =====================================================================
  // --- FUNGSI MARK SERVICE REQUEST ON THE WAY ---
  // =====================================================================
  Future<ApiResponse<ServiceRequest>> markServiceRequestOnTheWay({
    required String token,
    required int ticketId,
    required int estimatedArrivalMinutes,
  }) async {
    final url = Uri.parse('$baseUrl/technician/service-requests/$ticketId/on-the-way');

    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'estimated_arrival_minutes': estimatedArrivalMinutes}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return ApiResponse(
          success: true,
          message: responseData['message'] ?? 'Ticket ditandai On The Way.',
          data: responseData['data'] != null ? ServiceRequest.fromJson(responseData['data']) : null,
        );
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi Anda telah habis. Silakan login kembali.');
      } else if (response.statusCode == 404) {
        return ApiResponse(success: false, message: 'Tiket tidak ditemukan.');
      } else if (response.statusCode == 422) {
        return ApiResponse(success: false, message: _extractErrorMessage(response));
      } else {
        return ApiResponse(success: false, message: 'Gagal menandai On The Way (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI START SERVICE REQUEST (Mulai Kerja) ---
  // =====================================================================
  Future<ApiResponse<ServiceRequest>> startServiceRequest({
    required String token,
    required int ticketId,
    required List<AppFile> beforePhotos, // Diubah agar adaptif Web/Mobile
  }) async {
    final url = Uri.parse('$baseUrl/technician/service-requests/$ticketId/start');

    if (beforePhotos.isEmpty) {
      return ApiResponse(success: false, message: 'Minimal harus ada 1 foto sebelum perbaikan.');
    }

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({'Accept': 'application/json', 'Authorization': 'Bearer $token'});

      for (int i = 0; i < beforePhotos.length; i++) {
        final file = beforePhotos[i];
        try {
          if (kIsWeb) {
            // WEB MODE: Wajib pakai Bytes
            if (file.bytes == null) throw Exception("Bytes kosong pada Web.");
            request.files.add(http.MultipartFile.fromBytes('before_photos[]', file.bytes!, filename: file.name));
          } else {
            // MOBILE MODE: Pakai Path
            if (file.path == null) throw Exception("Path kosong pada Mobile.");
            request.files.add(await http.MultipartFile.fromPath('before_photos[]', file.path!));
          }
        } catch (e) {
           return ApiResponse(success: false, message: 'Gagal membaca file foto ${file.name}.');
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return ApiResponse(
          success: true,
          message: responseData['message'] ?? 'Ticket masuk ke In Progress.',
          data: responseData['data'] != null ? ServiceRequest.fromJson(responseData['data']) : null,
        );
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis. Silakan login kembali.');
      } else if (response.statusCode == 422) {
        return ApiResponse(success: false, message: _extractErrorMessage(response));
      } else {
        return ApiResponse(success: false, message: 'Gagal memulai tugas (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI COMPLETE SERVICE REQUEST (Selesai Kerja) ---
  // =====================================================================
  Future<ApiResponse<ServiceRequest>> completeServiceRequest({
    required String token,
    required int ticketId,
    required String completionNotes,
    required List<AppFile> afterPhotos, // Diubah agar adaptif Web/Mobile
  }) async {
    final url = Uri.parse('$baseUrl/technician/service-requests/$ticketId/complete');

    if (afterPhotos.isEmpty) {
      return ApiResponse(success: false, message: 'Minimal harus ada 1 foto setelah perbaikan.');
    }

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({'Accept': 'application/json', 'Authorization': 'Bearer $token'});
      request.fields['completion_notes'] = completionNotes;

      for (int i = 0; i < afterPhotos.length; i++) {
        final file = afterPhotos[i];
        try {
          if (kIsWeb) {
            if (file.bytes == null) throw Exception("Bytes kosong.");
            request.files.add(http.MultipartFile.fromBytes('after_photos[]', file.bytes!, filename: file.name));
          } else {
            if (file.path == null) throw Exception("Path kosong.");
            request.files.add(await http.MultipartFile.fromPath('after_photos[]', file.path!));
          }
        } catch (e) {
           return ApiResponse(success: false, message: 'Gagal membaca file foto ${file.name}.');
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return ApiResponse(
          success: true,
          message: responseData['message'] ?? 'Ticket berhasil diselesaikan.',
          data: responseData['data'] != null ? ServiceRequest.fromJson(responseData['data']) : null,
        );
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis. Silakan login kembali.');
      } else if (response.statusCode == 422) {
        return ApiResponse(success: false, message: _extractErrorMessage(response));
      } else {
        return ApiResponse(success: false, message: 'Gagal menyelesaikan tugas (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI LOGIN ---
  // =====================================================================
  Future<ApiResponse<String>> login(String loginUser, String password) async {
    final url = Uri.parse('$baseUrl/technician/login');
    try {
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: json.encode({'login': loginUser, 'password': password}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final token = responseData['data']?['token']?.toString();
        if (token != null) {
          return ApiResponse(success: true, message: responseData['message'] ?? 'Login berhasil.', data: token);
        } else {
          return ApiResponse(success: false, message: 'Format token dari server tidak valid.');
        }
      } else if (response.statusCode == 401 || response.statusCode == 422) {
        return ApiResponse(success: false, message: json.decode(response.body)['message'] ?? 'Login gagal.');
      } else {
        return ApiResponse(success: false, message: 'Gagal login (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI LOGOUT ---
  // =====================================================================
  Future<ApiResponse<String>> logout(String token) async {
    final url = Uri.parse('$baseUrl/technician/logout');
    try {
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return ApiResponse(success: true, message: json.decode(response.body)['message'] ?? 'Logout berhasil.');
      } else {
        return ApiResponse(success: false, message: 'Gagal logout atau sesi habis.');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI GET ME (PROFIL) ---
  // =====================================================================
  Future<ApiResponse<TechnicianMeResponse>> getMe(String token) async {
    final url = Uri.parse('$baseUrl/technician/me');
    try {
      final response = await http.get(url, headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'});

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          return ApiResponse(success: true, message: 'Berhasil.', data: TechnicianMeResponse.fromJson(responseData['data']));
        }
        return ApiResponse(success: false, message: 'Data profil tidak ditemukan.');
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis. Silakan login kembali.');
      } else {
        return ApiResponse(success: false, message: 'Gagal (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI GET HOTLINE ---
  // =====================================================================
  Future<ApiResponse<HotlineResponse>> getHotline(String token) async {
    final url = Uri.parse('$baseUrl/technician/hotline');
    try {
      final response = await http.get(url, headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'});

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          return ApiResponse(success: true, message: 'Berhasil.', data: HotlineResponse.fromJson(responseData['data']));
        }
        return ApiResponse(success: false, message: 'Data tidak ditemukan.');
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis. Silakan login kembali.');
      } else {
        return ApiResponse(success: false, message: 'Gagal (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI UPDATE PROFIL ---
  // =====================================================================
  Future<ApiResponse<TechnicianMeResponse>> updateProfile({
    required String token,
    String? name,
    String? email,
    String? mobileNo,
    String? password,
    String? passwordConfirmation,
    bool? notificationEnabled,
    String? skills,
    String? certifications,
    AppFile? profilePhoto, // Adaptif Web/Mobile
  }) async {
    final url = Uri.parse('$baseUrl/technician/profile');
    var request = http.MultipartRequest('PATCH', url);
    request.headers.addAll({'Accept': 'application/json', 'Authorization': 'Bearer $token'});

    if (name != null) request.fields['name'] = name;
    if (email != null) request.fields['email'] = email;
    if (mobileNo != null) request.fields['mobile_no'] = mobileNo;
    if (password != null && password.isNotEmpty) {
      request.fields['password'] = password;
      if (passwordConfirmation != null) request.fields['password_confirmation'] = passwordConfirmation;
    }
    if (notificationEnabled != null) request.fields['notification_enabled'] = notificationEnabled ? '1' : '0';
    if (skills != null) request.fields['skills'] = skills;
    if (certifications != null) request.fields['certifications'] = certifications;

    if (profilePhoto != null) {
      try {
        if (kIsWeb) {
          request.files.add(http.MultipartFile.fromBytes('profile_photo', profilePhoto.bytes!, filename: profilePhoto.name));
        } else {
          request.files.add(await http.MultipartFile.fromPath('profile_photo', profilePhoto.path!));
        }
      } catch (e) {
        return ApiResponse(success: false, message: 'Gagal membaca file foto profil.');
      }
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          message: json.decode(response.body)['message'] ?? 'Profil berhasil diperbarui.',
          data: TechnicianMeResponse.fromJson(json.decode(response.body)['data']),
        );
      } else if (response.statusCode == 422) {
        return ApiResponse(success: false, message: _extractErrorMessage(response));
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis.');
      } else {
        return ApiResponse(success: false, message: 'Gagal (Error: ${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI GET SERVICE REQUESTS (DAFTAR TUGAS) ---
  // =====================================================================
  Future<ApiResponse<List<ServiceRequest>>> getServiceRequests(String token, {String? status}) async {
    String urlString = '$baseUrl/technician/service-requests';
    if (status != null && status.isNotEmpty) urlString += '?status=${Uri.encodeComponent(status)}';
    final url = Uri.parse(urlString);

    try {
      final response = await http.get(url, headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null && responseData['data'] is List) {
          List<ServiceRequest> tasks = (responseData['data'] as List).map((json) => ServiceRequest.fromJson(json)).toList();
          return ApiResponse(success: true, message: 'Berhasil.', data: tasks);
        }
        return ApiResponse(success: false, message: 'Format data tidak sesuai ekspektasi.', data: []);
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis.');
      } else {
        return ApiResponse(success: false, message: 'Gagal (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI GET SERVICE REQUEST DETAIL ---
  // =====================================================================
  Future<ApiResponse<ServiceRequest>> getServiceRequestDetail(String token, int ticketId) async {
    final url = Uri.parse('$baseUrl/technician/service-requests/$ticketId');
    try {
      final response = await http.get(url, headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          return ApiResponse(success: true, message: 'Berhasil.', data: ServiceRequest.fromJson(responseData['data']));
        }
        return ApiResponse(success: false, message: 'Format data tidak sesuai.');
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis.');
      } else if (response.statusCode == 404) {
        return ApiResponse(success: false, message: 'Tugas tidak ditemukan.');
      } else {
        return ApiResponse(success: false, message: 'Gagal (${response.statusCode}).');
      }
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }
}