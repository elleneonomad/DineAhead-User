import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Models/cuisine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/restaurants.dart';
import '../Models/table_model.dart';

class ApiService {
  static const String baseUrl = "http://dineahead.space/api";

  // SEND VERIFICATION CODE
  static Future<Map<String, dynamic>> sendVerifyCode(String email) async {
    final url = Uri.parse("$baseUrl/send_verify_code");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "type": "user"},
        body: jsonEncode({"email": email}),
      );

      Map<String, dynamic> body = {};
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = {"msg": response.body};
      }

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": body['msg'] ?? "Verification code sent",
          "data": body['data'] ?? {}
        };
      } else {
        return {
          "success": false,
          "message": body['msg'] ?? "Failed to send verification code"
        };
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String verifyCode,
    // String avatar = "avatar.png",
  }) async {
    final url = Uri.parse("$baseUrl/register");
    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "type": "user"
        },
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "verify_code": verifyCode,
          // "avatar": avatar,
        }),
      );

      Map<String, dynamic> body = {};
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = {"msg": response.body};
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {"success": true, "data": body['data'] ?? {}};
      } else {
        return {
          "success": false,
          "message": body["msg"] ?? "Registration failed"
        };
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/login");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "type": "user"},
        body: jsonEncode({"email": email, "password": password}),
      );

      Map<String, dynamic> body = {};
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = {"msg": response.body};
      }

      if (response.statusCode == 200) {
        final token = body['data']['token'] ?? "";

        // ✅ Save token to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        return {"success": true, "data": body['data']};
      } else {
        return {"success": false, "message": body["msg"] ?? "Login failed"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<List<Cuisine>> getCuisines() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception("No token found, please login");
    }

    final url = Uri.parse("$baseUrl/cuisine/public-list");
    final response = await http.get(
      url,
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
        "type": "user"
      },
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final List data = jsonResponse['data'];
      print("cusine" + data.toString());
      return data.map((e) => Cuisine.fromJson(e)).toList();
    } else {
      throw Exception(
          "Failed with status ${response.statusCode}: ${response.body}");
    }
  }

  // get Restaurants to display to homepage
  static Future<List<Restaurant>> getRestaurants() async {
    final url = Uri.parse("$baseUrl/home");
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception("No token found, please login");
    }
    final response = await http.get(
      url,
      headers: {
        "Accept": "application/json",
        "type": "user",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final List data = jsonResponse['data']['data']; // nested "data"
      return data.map((e) => Restaurant.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load restaurants: ${response.body}");
    }
  }

  // get table of each restaurant
static Future<List<TableModel>> getTables(String storeId, String token) async {
  final url = Uri.parse("$baseUrl/table/public-list?store_id=$storeId");
  final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');


  final response = await http.get(
    url,
    headers: {
      "Accept": "application/json",
      "Authorization": "Bearer $token",
      "type": "user"
    },
  );

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    final List data = jsonResponse['data'];
    return data.map((e) => TableModel.fromJson(e)).toList();
  } else {
    throw Exception(
        "Failed to load tables: ${response.statusCode} ${response.body}");
  }
}

}
