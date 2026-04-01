import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String fastApiBaseUrl = "https://path-to-peace.onrender.com"; // FastAPI backend
  static const String nodeApiBaseUrl = "https://path-node.onrender.com"; // Node.js backend

  // **Wake Up Backends**
  Future<void> wakeUpBackends() async {
    print("🚀 Waking up backends...");
    try {
      // Fire and forget requests to root endpoints to wake them up
      http.get(Uri.parse(fastApiBaseUrl)).timeout(const Duration(seconds: 5));
      http.get(Uri.parse(nodeApiBaseUrl)).timeout(const Duration(seconds: 5));
    } catch (e) {
      // Ignore errors, this is just a warm-up
      print("⚠️ Backend wake-up error (ignored): $e");
    }
  }

  // **Signup API (Using Node.js)**
  Future<bool> signUp(String username, String password, String email, String name, String role) async {
    final url = Uri.parse('$nodeApiBaseUrl/api/signup'); // Updated endpoint

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'email': email,
          'name': name,
          'role': role, // Added role
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print("❌ Signup failed: ${response.body}");
        return false;
      }
    } catch (e) {
      print("⚠️ Error during signup: $e");
      return false;
    }
  }

  // **Login API (Using Node.js)**
// **Login API (Using FastAPI)**
// **Login API (Using FastAPI)**
  Future<String?> login(String username, String password, String role) async {
    final url = Uri.parse('$fastApiBaseUrl/${role.toLowerCase()}/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String? token = data["token"];
        if (token == null) {
          print("❌ Error: Token not found in response.");
          return null;
        }

        // Save the token
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);
        print("✅ Token saved: $token");

        return token;
      } else {
        final errorData = jsonDecode(response.body);
        print("❌ Login failed: ${errorData['message'] ?? response.body}");
        return null;
      }
    } catch (e) {
      print("⚠️ Error during login: $e");
      return null;
    }
  }

  // **Logout Function**
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  // **Get Stored Token**
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    print("🔍 Retrieved Token: $token");  // Debugging line

    return token;
  }

  // **Get Student Details (Using FastAPI)**
// **Get Student Details (Using FastAPI)**
  Future<Map<String, dynamic>?> getStudentDetails() async {
    final token = await getToken();
    if (token == null) {
      print("❌ No token found, user not logged in.");
      return null;
    }

    final url = Uri.parse('$fastApiBaseUrl/students/me');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("❌ Failed to fetch student details: ${response.body}");
        return null;
      }
    } catch (e) {
      print("⚠️ Error fetching student details: $e");
      return null;
    }
  }

// **Get Caretaker Details (Using FastAPI)**
  Future<Map<String, dynamic>?> getCaretakerDetails() async {
    final token = await getToken();
    if (token == null) {
      print("❌ No token found, user not logged in.");
      return null;
    }

    final url = Uri.parse('$fastApiBaseUrl/caretaker/me');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("❌ Failed to fetch caretaker details: ${response.body}");
        return null;
      }
    } catch (e) {
      print("⚠️ Error fetching caretaker details: $e");
      return null;
    }
  }


  // **Update Student Profile (Using FastAPI)**
  Future<bool> updateStudentProfile(Map<String, dynamic> profileData) async {
    final token = await getToken();
    if (token == null) {
      print("❌ No token found, user not logged in.");
      return false;
    }

    final url = Uri.parse('$fastApiBaseUrl/students/me'); // Using FastAPI backend

    try {
      print("📤 Sending Update Request to: $url");
      print("📤 Request Body: ${jsonEncode(profileData)}");

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(profileData),
      );

      print("📥 Response Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey("new_token")) {
          String newToken = data["new_token"];
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("token", newToken);
          print("✅ New token saved: $newToken");
        }
        print("✅ Profile updated successfully");
        return true;
      } else {
        // Handle other status codes (e.g., 400, 401, 500)
        final errorData = jsonDecode(response.body);
        print("❌ Failed to update profile: ${errorData['message'] ?? response.body}");
        return false;
      }
    } catch (e) {
      print("⚠️ Error updating profile: $e");
      return false;
    }
  }

  // **Update Caretaker Profile (Using FastAPI)**
  Future<bool> updateCaretakerProfile(Map<String, dynamic> profileData) async {
    final token = await getToken();
    if (token == null) {
      print("❌ No token found, user not logged in.");
      return false;
    }

    final url = Uri.parse('$fastApiBaseUrl/caretaker/me'); // Using FastAPI backend

    try {
      print("📤 Sending Update Request to: $url");
      print("📤 Request Body: ${jsonEncode(profileData)}");

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(profileData),
      );

      print("📥 Response Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey("new_token")) {
          String newToken = data["new_token"];
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("token", newToken);
          print("✅ New token saved: $newToken");
        }
        print("✅ Caretaker profile updated successfully");
        return true;
      } else {
        print("❌ Failed to update caretaker profile: ${response.body}");
        return false;
      }
    } catch (e) {
      print("⚠️ Error updating caretaker profile: $e");
      return false;
    }
  }
  // **Get All Students (Using FastAPI)**
  Future<List<String>?> getAllStudents() async {
    final token = await getToken();
    if (token == null) {
      print("❌ No token found, user not logged in.");
      return null;
    }

    final url = Uri.parse('$fastApiBaseUrl/students'); // Using FastAPI backend

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<String>.from(data); // Convert the list of usernames to a List<String>
      } else {
        print("❌ Failed to fetch all students: ${response.body}");
        return null;
      }
    } catch (e) {
      print("⚠️ Error fetching all students: $e");
      return null;
    }
  }
}