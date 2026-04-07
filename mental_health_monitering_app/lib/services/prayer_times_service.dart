import 'dart:convert';
import 'package:http/http.dart' as http;

class PrayerTimesService {
  static const String _baseUrl = 'http://api.aladhan.com/v1';

  /// Get prayer times for a specific location and date
  static Future<Map<String, String>?> getPrayerTimes({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) async {
    try {
      final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final response = await http.get(
        Uri.parse('$_baseUrl/timings/$dateString?latitude=$latitude&longitude=$longitude&method=3'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timings = data['data']['timings'];
        
        return {
          'fajr': timings['Fajr'],
          'sunrise': timings['Sunrise'],
          'dhuhr': timings['Dhuhr'],
          'asr': timings['Asr'],
          'maghrib': timings['Maghrib'],
          'isha': timings['Isha'],
        };
      }
    } catch (e) {
      // Silently handle the error and return null
    }
    return null;
  }

  /// Get current user's location and return prayer times
  static Future<Map<String, String>?> getPrayerTimesForCurrentLocation({
    required DateTime date,
  }) async {
    // For now, using a default location (Karachi, Pakistan) as geolocation isn't set up
    // In a real implementation, you would use the geolocator package to get the user's current location
    return getPrayerTimes(
      latitude: 24.8607, // Karachi latitude
      longitude: 67.0011, // Karachi longitude
      date: date,
    );
  }
}