import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/tour.dart';
import '../models/user_profile.dart';
import '../models/trip_model.dart';
import '../models/chat_message.dart';
import '../models/guide.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.15:5000/api";

  static String? _token;

  static void setToken(String token) => _token = token;
  static String? getToken() => _token;
  static void clearToken() => _token = null;

  static Map<String, String> get _headers => {
        "Content-Type": "application/json",
        if (_token != null) "Authorization": "Bearer $_token",
      };

  // ════════════════════════════════════════
  // AUTH
  // ════════════════════════════════════════
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: _headers,
      body: jsonEncode({"name": name, "email": email, "password": password}),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: _headers,
      body: jsonEncode({"email": email, "password": password}),
    );
    final data = _handleResponse(res);
    if (data["token"] != null) {
      setToken(data["token"]);
    }
    return data;
  }

  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/forgot-password"),
      headers: _headers,
      body: jsonEncode({"email": email}),
    );
    return _handleResponse(res);
  }

  // ════════════════════════════════════════
  // TOUR
  // ════════════════════════════════════════
  static Future<List<Tour>> getTours() async {
    final res = await http.get(
      Uri.parse("$baseUrl/tours"),
      headers: _headers,
    );
    final data = _handleResponse(res);
    final list = data is List ? data : (data["data"] ?? data["tours"] ?? []);
    return (list as List).map((e) => Tour.fromJson(e)).toList();
  }

  static Future<Tour> getTourById(String id) async {
    final res = await http.get(
      Uri.parse("$baseUrl/tours/$id"),
      headers: _headers,
    );
    final data = _handleResponse(res);
    return Tour.fromJson(data is Map ? data : data["data"]);
  }

  // ════════════════════════════════════════
  // PROFILE
  // ════════════════════════════════════════
  static Future<UserProfile> getProfile() async {
    final res = await http.get(
      Uri.parse("$baseUrl/users/me"),
      headers: _headers,
    );
    final data = _handleResponse(res);
    return UserProfile.fromJson(data is Map ? data : data["data"]);
  }

  static Future<UserProfile> updateProfile(Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse("$baseUrl/users/me"),
      headers: _headers,
      body: jsonEncode(body),
    );
    final data = _handleResponse(res);
    return UserProfile.fromJson(data is Map ? data : data["data"]);
  }

  static Future<Map<String, dynamic>> changePassword(
      String oldPass, String newPass) async {
    final res = await http.post(
      Uri.parse("$baseUrl/change-password"),
      headers: _headers,
      body: jsonEncode({"oldPassword": oldPass, "newPassword": newPass}),
    );
    return _handleResponse(res);
  }

  // ════════════════════════════════════════
  // TRIP
  // ════════════════════════════════════════
  static Future<TripModel> createTrip({
    required String tourId,
    required DateTime startDate,
    required int members,
    String? guideId,
  }) async {
    final body = {
      "tourId": tourId,
      "startDate": startDate.toIso8601String(),
      "members": members,
      if (guideId != null) "guideId": guideId,
    };

    final res = await http.post(
      Uri.parse("$baseUrl/trips"),
      headers: _headers,
      body: jsonEncode(body),
    );

    final data = _handleResponse(res);
    // Backend trả { msg, data: {...} }
    return TripModel.fromJson(data["data"] ?? data);
  }

  static Future<List<TripModel>> getMyTrips() async {
    final res = await http.get(
      Uri.parse("$baseUrl/trips/my"),
      headers: _headers,
    );

    debugPrint("=== getMyTrips ===");
    debugPrint("Status: ${res.statusCode}");
    debugPrint("Body: ${res.body}");

    final data = _handleResponse(res);

    // ✅ Backend trả { msg, count, data: [...] }
    // KHÔNG phải array thẳng → phải lấy data["data"]
    List rawList;
    if (data is List) {
      // phòng trường hợp backend đổi về array thẳng
      rawList = data;
    } else if (data["data"] is List) {
      rawList = data["data"];
    } else {
      rawList = [];
    }

    debugPrint("Trips count: ${rawList.length}");
    for (var t in rawList) {
      debugPrint("  → ${t['_id']} | status: ${t['status']}");
    }

    return rawList.map((e) => TripModel.fromJson(e)).toList();
  }

  static Future<void> deleteTrip(String id) async {
    await http.delete(
      Uri.parse("$baseUrl/trips/$id"),
      headers: _headers,
    );
  }

  static Future<Map<String, dynamic>> updateTripStatus(
      String id, String status) async {
    final res = await http.put(
      Uri.parse("$baseUrl/trips/$id/status"),
      headers: _headers,
      body: jsonEncode({"status": status}),
    );
    return _handleResponse(res);
  }

  // ════════════════════════════════════════
  // GUIDE
  // ════════════════════════════════════════
  static Future<List<GuideModel>> getGuides() async {
    final res = await http.get(
      Uri.parse("$baseUrl/guides"),
      headers: _headers,
    );
    final data = _handleResponse(res);
    final list = data is List ? data : (data["data"] ?? []);
    return (list as List).map((e) => GuideModel.fromJson(e)).toList();
  }

  // ════════════════════════════════════════
  // CHAT
  // ════════════════════════════════════════
  static Future<List<ChatMessage>> getMessages(String id) async {
    final res = await http.get(
      Uri.parse("$baseUrl/chats/$id"),
      headers: _headers,
    );
    final data = _handleResponse(res);
    final list = data is List ? data : (data["data"] ?? []);
    return (list as List).map((e) => ChatMessage.fromJson(e)).toList();
  }

  static Future<ChatMessage> sendMessage(String id, String content) async {
    final res = await http.post(
      Uri.parse("$baseUrl/chats/$id"),
      headers: _headers,
      body: jsonEncode({"content": content}),
    );
    final data = _handleResponse(res);
    return ChatMessage.fromJson(data["data"] ?? data);
  }

  static Future<void> markMessagesRead(String id) async {
    await http.post(
      Uri.parse("$baseUrl/chats/$id/read"),
      headers: _headers,
    );
  }

  // ════════════════════════════════════════
  // HELPER
  // ════════════════════════════════════════
  static dynamic _handleResponse(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body;
    }
    final msg = body["msg"] ?? body["message"] ?? "Lỗi không xác định";
    throw ApiException(msg, res.statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => "ApiException($statusCode): $message";
}