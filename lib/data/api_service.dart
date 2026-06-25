import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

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

  // --- FUNGSI LOGIN ---
  Future<ApiResponse<String>> login(String loginUser, String password) async {
    final url = Uri.parse('$baseUrl/technician/login');

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: LOGIN");
    debugPrint("🌐 URL: $url");
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'login': loginUser,
          'password': password,
        }),
      );

      debugPrint("📡 [ApiService] LOGIN - Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final token = responseData['data']?['token']?.toString();
        
        if (token != null) {
          return ApiResponse(success: true, message: responseData['message'] ?? 'Login berhasil.', data: token);
        } else {
          return ApiResponse(success: false, message: 'Format token dari server tidak valid.');
        }
      } else if (response.statusCode == 401 || response.statusCode == 422) {
        final Map<String, dynamic> errorData = json.decode(response.body);
        return ApiResponse(success: false, message: errorData['message'] ?? 'Login gagal. Periksa kredensial Anda.');
      } else {
        return ApiResponse(success: false, message: 'Gagal login (Error Code: ${response.statusCode}).');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] LOGIN - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan. Periksa koneksi internet Anda.');
    }
  }

  // --- FUNGSI LOGOUT ---
  Future<ApiResponse<String>> logout(String token) async {
    final url = Uri.parse('$baseUrl/technician/logout');

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: LOGOUT");
    debugPrint("🌐 URL: $url");

    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint("📡 [ApiService] LOGOUT - Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return ApiResponse(success: true, message: responseData['message'] ?? 'Logout technician berhasil.');
      } else {
        return ApiResponse(success: false, message: 'Gagal logout atau sesi telah habis.');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] LOGOUT - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // --- FUNGSI GET ME (PROFIL) ---
  Future<ApiResponse<TechnicianMeResponse>> getMe(String token) async {
    final url = Uri.parse('$baseUrl/technician/me');

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: GET ME (PROFIL)");
    debugPrint("🌐 URL: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint("📡 [ApiService] GET ME - Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          return ApiResponse(
            success: true,
            message: 'Berhasil mengambil profil.',
            data: TechnicianMeResponse.fromJson(responseData['data']),
          );
        } else {
          return ApiResponse(success: false, message: 'Data profil tidak ditemukan.');
        }
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi Anda telah habis. Silakan login kembali.');
      } else {
        return ApiResponse(success: false, message: 'Gagal mengambil profil (${response.statusCode}).');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] GET ME - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // --- FUNGSI GET HOTLINE ---
  Future<ApiResponse<HotlineResponse>> getHotline(String token) async {
    final url = Uri.parse('$baseUrl/technician/hotline');

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: GET HOTLINE");
    debugPrint("🌐 URL: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint("📡 [ApiService] GET HOTLINE - Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          return ApiResponse(
            success: true,
            message: 'Berhasil mengambil data hotline.',
            data: HotlineResponse.fromJson(responseData['data']),
          );
        } else {
          return ApiResponse(success: false, message: 'Data tidak ditemukan.');
        }
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi Anda telah habis. Silakan login kembali.');
      } else {
        return ApiResponse(success: false, message: 'Gagal mengambil data (${response.statusCode}).');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] GET HOTLINE - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // --- FUNGSI UPDATE PROFIL ---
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
    String? profilePhotoPath, 
  }) async {
    final url = Uri.parse('$baseUrl/technician/profile');
    var request = http.MultipartRequest('PATCH', url);

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: UPDATE PROFILE");
    debugPrint("🌐 URL: $url");

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    if (name != null) request.fields['name'] = name;
    if (email != null) request.fields['email'] = email;
    if (mobileNo != null) request.fields['mobile_no'] = mobileNo;
    
    if (password != null && password.isNotEmpty) {
      request.fields['password'] = password;
      if (passwordConfirmation != null) {
        request.fields['password_confirmation'] = passwordConfirmation;
      }
    }

    if (notificationEnabled != null) {
      request.fields['notification_enabled'] = notificationEnabled ? '1' : '0';
    }
    
    if (skills != null) request.fields['skills'] = skills;
    if (certifications != null) request.fields['certifications'] = certifications;

    if (profilePhotoPath != null && profilePhotoPath.isNotEmpty) {
      try {
        request.files.add(await http.MultipartFile.fromPath('profile_photo', profilePhotoPath));
      } catch (e) {
        return ApiResponse(success: false, message: 'Gagal membaca file foto profil.');
      }
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("📡 [ApiService] UPDATE PROFILE - Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return ApiResponse(
          success: true,
          message: responseData['message'] ?? 'Profil berhasil diperbarui.',
          data: TechnicianMeResponse.fromJson(responseData['data']),
        );
      } else if (response.statusCode == 422) {
        final Map<String, dynamic> errorData = json.decode(response.body);
        return ApiResponse(success: false, message: errorData['message'] ?? 'Data yang dikirimkan tidak valid.');
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi Anda telah habis. Silakan login kembali.');
      } else {
        return ApiResponse(success: false, message: 'Gagal memperbarui profil (Error: ${response.statusCode}).');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] UPDATE PROFILE - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI GET SERVICE REQUESTS (DAFTAR TUGAS) ---
  // =====================================================================
  Future<ApiResponse<List<ServiceRequest>>> getServiceRequests(String token, {String? status}) async {
    String urlString = '$baseUrl/technician/service-requests';
    if (status != null && status.isNotEmpty) {
      urlString += '?status=${Uri.encodeComponent(status)}';
    }

    final url = Uri.parse(urlString);

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: GET ALL TASKS");
    debugPrint("🌐 URL: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint("📡 [ApiService] GET ALL TASKS - Status Code: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['data'] != null && responseData['data'] is List) {
          List<dynamic> dataList = responseData['data'];
          List<ServiceRequest> tasks = dataList.map((json) => ServiceRequest.fromJson(json)).toList();
          
          return ApiResponse(
            success: true,
            message: 'Berhasil mengambil daftar tugas.',
            data: tasks,
          );
        } else {
          return ApiResponse(success: false, message: 'Format data tidak sesuai ekspektasi.', data: []);
        }
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi Anda telah habis. Silakan login kembali.');
      } else {
        return ApiResponse(success: false, message: 'Gagal mengambil daftar tugas (${response.statusCode}).');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] GET ALL TASKS - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }

  // =====================================================================
  // --- FUNGSI GET SERVICE REQUEST DETAIL ---
  // =====================================================================
  Future<ApiResponse<ServiceRequest>> getServiceRequestDetail(String token, int ticketId) async {
    final url = Uri.parse('$baseUrl/technician/service-requests/$ticketId');

    debugPrint("\n=======================================================");
    debugPrint("🚀 [ApiService] MEMULAI REQUEST: GET TASK DETAIL ID: $ticketId");
    debugPrint("🌐 URL: $url");

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint("📡 [ApiService] GET TASK DETAIL - Status Code: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['data'] != null) {
          return ApiResponse(
            success: true,
            message: 'Berhasil mengambil detail tugas.',
            data: ServiceRequest.fromJson(responseData['data']),
          );
        } else {
          return ApiResponse(success: false, message: 'Format data tidak sesuai ekspektasi.');
        }
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi Anda telah habis. Silakan login kembali.');
      } else if (response.statusCode == 404) {
        return ApiResponse(success: false, message: 'Tugas tidak ditemukan.');
      } else {
        return ApiResponse(success: false, message: 'Gagal mengambil detail tugas (${response.statusCode}).');
      }
    } catch (e) {
      debugPrint("💥 [ApiService] GET TASK DETAIL - ERROR JARINGAN: $e");
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan.');
    }
  }
}