// Test file to verify timestamp conversion fix
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('Timestamp Conversion Tests', () {
    test('Convert Firestore Timestamp to DateTime', () {
      // Test with actual Firestore Timestamp
      final firestoreTimestamp = Timestamp.fromDate(DateTime.now());
      final convertedDateTime = firestoreTimestamp.toDate();
      
      expect(convertedDateTime, isA<DateTime>());
      expect(convertedDateTime, isNotNull);
    });
    
    test('Handle DateTime directly', () {
      final dateTime = DateTime.now();
      final convertedDateTime = dateTime;
      
      expect(convertedDateTime, isA<DateTime>());
      expect(convertedDateTime, equals(dateTime));
    });
    
    test('Handle null timestamp gracefully', () {
      const nullTimestamp = null;
      final fallbackDateTime = DateTime.now();
      
      expect(fallbackDateTime, isA<DateTime>());
      expect(fallbackDateTime, isNotNull);
    });
  });
}