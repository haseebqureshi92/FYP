import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';
import 'package:mental_health_app/firebase_options.dart';

void main() {
  // Initialize Flutter binding for tests
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('AIMidmateAssistantService Tests', () {
    
    setUpAll(() async {
      // Initialize Firebase for testing
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });
    
    late AIMidmateAssistantService service;
    
    setUp(() {
      service = AIMidmateAssistantService();
    });
    
    test('Service initializes correctly after Firebase init', () {
      expect(service, isNotNull);
      expect(service, isA<AIMidmateAssistantService>());
    });
    
    test('Service creates singleton instance', () {
      final service1 = AIMidmateAssistantService();
      final service2 = AIMidmateAssistantService();
      
      expect(service1, equals(service2));
      expect(identical(service1, service2), isTrue);
    });
    
    test('Configuration check method works', () {
      final isConfigured = service.isProperlyConfigured();
      expect(isConfigured, isA<bool>());
    });
    
    test('Service methods exist and are callable', () {
      expect(service.generateMidmateResponse, isA<Function>());
      expect(service.analyzeEmotions, isA<Function>());
      expect(service.analyzeStress, isA<Function>());
      expect(service.getConversationHistory, isA<Function>());
      expect(service.clearConversationHistory, isA<Function>());
    });
    
    test('Method signatures accept correct parameters', () {
      // These should not throw compilation errors
      expect(() => service.generateMidmateResponse(
        userMessage: 'test message', 
        userId: 'test-user'
      ), returnsNormally);
      
      expect(() => service.analyzeEmotions('test emotion text'), returnsNormally);
      expect(() => service.analyzeStress('test stress text'), returnsNormally);
      expect(() => service.getConversationHistory('test-user'), returnsNormally);
      expect(() => service.clearConversationHistory('test-user'), returnsNormally);
    });
  });
}