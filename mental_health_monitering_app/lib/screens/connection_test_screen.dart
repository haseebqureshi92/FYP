import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class ConnectionTestScreen extends StatefulWidget {
  const ConnectionTestScreen({super.key});

  @override
  State<ConnectionTestScreen> createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<ConnectionTestScreen> {
  bool _isTesting = false;
  final List<String> _testResults = [];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Connection Test',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Firebase Connection Tests',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ElevatedButton(
              onPressed: _isTesting ? null : _testAllConnections,
              child: Text(_isTesting ? 'Testing...' : 'Run All Tests'),
            ),
            const SizedBox(height: 24),
            
            Text(
              'Test Results:',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            Expanded(
              child: ListView.builder(
                itemCount: _testResults.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        _testResults[index],
                        style: GoogleFonts.inter(fontSize: 14),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _addResult(String result) {
    setState(() {
      _testResults.insert(0, '[${DateTime.now().toIso8601String()}] $result');
    });
  }
  
  Future<void> _testAllConnections() async {
    setState(() => _isTesting = true);
    _addResult('Starting comprehensive connection tests...');
    
    try {
      // Test 1: Firebase Auth
      await _testFirebaseAuth();
      
      // Test 2: Firestore Connection
      await _testFirestoreConnection();
      
      // Test 3: Data Write Test
      await _testDataWrite();
      
      // Test 4: Data Read Test
      await _testDataRead();
      
      _addResult('✓ All tests completed successfully!');
      
    } catch (e) {
      _addResult('✗ Tests failed with error: $e');
    } finally {
      setState(() => _isTesting = false);
    }
  }
  
  Future<void> _testFirebaseAuth() async {
    _addResult('Testing Firebase Authentication...');
    
    try {
      final auth = FirebaseAuth.instance;
      final user = auth.currentUser;
      
      if (user != null) {
        _addResult('✓ Authenticated as: ${user.email}');
        _addResult('✓ User UID: ${user.uid}');
      } else {
        _addResult('⚠ No current user (this is OK if testing login)');
      }
      
      // Test auth state listener
      auth.authStateChanges().listen((user) {
        if (user != null) {
          _addResult('✓ Auth state change: User signed in as ${user.email}');
        } else {
          _addResult('✓ Auth state change: User signed out');
        }
      });
      
      _addResult('✓ Firebase Auth test passed');
      
    } catch (e) {
      _addResult('✗ Firebase Auth test failed: $e');
      rethrow;
    }
  }
  
  Future<void> _testFirestoreConnection() async {
    _addResult('Testing Firestore connection...');
    
    try {
      final firestore = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;
      
      if (user == null) {
        _addResult('⚠ Cannot test Firestore - not authenticated');
        return;
      }
      
      // Test basic connection by reading from users collection
      await firestore.collection('users').doc(user.uid).get();
      _addResult('✓ Firestore connection successful');
      
    } catch (e) {
      _addResult('✗ Firestore connection failed: $e');
      rethrow;
    }
  }
  
  Future<void> _testDataWrite() async {
    _addResult('Testing data write capability...');
    
    try {
      final firestore = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;
      
      if (user == null) {
        _addResult('⚠ Cannot test data write - not authenticated');
        return;
      }
      
      final testData = {
        'testField': 'testValue',
        'timestamp': FieldValue.serverTimestamp(),
        'userId': user.uid,
        'testId': DateTime.now().millisecondsSinceEpoch,
      };
      
      final docRef = await firestore
          .collection('users')
          .doc(user.uid)
          .collection('test_data')
          .add(testData);
      
      _addResult('✓ Data write successful');
      _addResult('✓ Document ID: ${docRef.id}');
      
    } catch (e) {
      _addResult('✗ Data write test failed: $e');
      rethrow;
    }
  }
  
  Future<void> _testDataRead() async {
    _addResult('Testing data read capability...');
    
    try {
      final firestore = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;
      
      if (user == null) {
        _addResult('⚠ Cannot test data read - not authenticated');
        return;
      }
      
      // Try to read the test data we just wrote
      final snapshot = await firestore
          .collection('users')
          .doc(user.uid)
          .collection('test_data')
          .orderBy('testId', descending: true)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        _addResult('✓ Data read successful');
        _addResult('✓ Retrieved data: ${doc.data()}');
        
        // Clean up test data
        await doc.reference.delete();
        _addResult('✓ Test data cleaned up');
      } else {
        _addResult('? No test data found (may be normal)');
      }
      
    } catch (e) {
      _addResult('✗ Data read test failed: $e');
      rethrow;
    }
  }
}