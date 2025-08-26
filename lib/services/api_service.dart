import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/poi.dart';

class ApiService {
  static const String baseUrl = 'https://your-api-server.com/api'; // Change this to your actual API URL
  
  static Future<bool> addPOI(POI poi) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/poi'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(poi.toJson()),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('POI added successfully: ${response.body}');
        return true;
      } else {
        print('Failed to add POI: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error adding POI: $e');
      return false;
    }
  }
  
  static Future<List<POI>> getPOIs(String projectId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/poi?projectId=$projectId'),
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => POI.fromJson(json)).toList();
      } else {
        print('Failed to get POIs: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting POIs: $e');
      return [];
    }
  }
}
