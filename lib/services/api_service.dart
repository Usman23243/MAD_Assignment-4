import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity_model.dart'; // Model file import karna zaroori hai

class ApiService {
  // Tumhara Beeceptor URL (Jo humne set kiya tha)
  final String baseUrl = "https://smart-tracker-fahad.free.beeceptor.com";

  // --- 1. Fetch Data (GET) ---
  // Server se data lata hai. Agar fail ho, to Offline data lata hai.
  Future<List<Activity>> fetchActivities() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/activities'));

      if (response.statusCode == 200) {
        // Server se data mil gaya
        List<dynamic> body = json.decode(response.body);

        // JSON ko Dart objects mein convert karo
        List<Activity> activities = body.map((dynamic item) => Activity.fromJson(item)).toList();

        // Is naye data ko mobile mein save karlo (Offline use ke liye)
        _saveLocally(activities);

        return activities;
      } else {
        // Agar server ne error diya (e.g. 404), to purana data uthao
        print("Server Error: ${response.statusCode}");
        return _getLocalActivities();
      }
    } catch (e) {
      // Agar internet nahi hai, to direct Offline data uthao
      print("Network Error: $e");
      return _getLocalActivities();
    }
  }

  // --- 2. Send Data (POST) ---
  // Nayi activity server par bhejta hai
  Future<bool> postActivity(double lat, double lng, String imagePath) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/activities'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "lat": lat,
          "lng": lng,
          "image": imagePath,
          "timestamp": DateTime.now().toString(), // Current time
        }),
      );

      // Agar status 200 (OK) hai to matlab save ho gaya
      return response.statusCode == 200;
    } catch (e) {
      print("Error posting data: $e");
      return false; // Fail ho gaya
    }
  }

  // --- 3. Local Storage (Offline Logic) ---

  // Data save karne ke liye
  void _saveLocally(List<Activity> list) async {
    final prefs = await SharedPreferences.getInstance();
    // Sirf aakhri 5 activities save karo taake storage full na ho
    var data = list.take(5).map((e) => e.toJson()).toList();
    await prefs.setString('offline_data', json.encode(data));
  }

  // Saved data wapis lane ke liye
  Future<List<Activity>> _getLocalActivities() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('offline_data');

    if (data == null) return []; // Agar kuch save nahi hai to khali list bhejo

    List<dynamic> body = json.decode(data);
    return body.map((e) => Activity.fromJson(e)).toList();
  }
}