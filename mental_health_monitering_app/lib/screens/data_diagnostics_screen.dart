import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class DataDiagnosticsScreen extends StatefulWidget {
  const DataDiagnosticsScreen({super.key});

  @override
  State<DataDiagnosticsScreen> createState() => _DataDiagnosticsScreenState();
}

class _DataDiagnosticsScreenState extends State<DataDiagnosticsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  bool _isTesting = false;
  final List<String> _diagnosticResults = [];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Data Diagnostics',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Diagnostic Tools',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Test Authentication
            ElevatedButton(
              onPressed: _isTesting ? null : _testAuthentication,
              child: Text(_isTesting ? 'Testing...' : 'Test Authentication'),
            ),
            const SizedBox(height: 8),
            
            // Test Firestore Connection
            ElevatedButton(
              onPressed: _isTesting ? null : _testFirestoreConnection,
              child: Text(_isTesting ? 'Testing...' : 'Test Firestore Connection'),
            ),
            const SizedBox(height: 8),
            
            // Test Data Saving
            ElevatedButton(
              onPressed: _isTesting ? null : _testDataSaving,
              child: Text(_isTesting ? 'Testing...' : 'Test Data Saving'),
            ),
            const SizedBox(height: 8),
            
            // Force Logout for Testing
            ElevatedButton(
              onPressed: _forceLogout,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Force Logout (Test Login)'),
            ),
            const SizedBox(height: 24),
            
            // Results Display
            Text(
              'Diagnostic Results:',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            Expanded(
              child: ListView.builder(
                itemCount: _diagnosticResults.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        _diagnosticResults[index],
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
      _diagnosticResults.insert(0, '[${DateTime.now().toIso8601String()}] $result');
    });
  }
  
  Future<void> _testAuthentication() async {
    setState(() => _isTesting = true);
    _addResult('Starting authentication test...');
    
    try {
      final user = _auth.currentUser;
      
      if (user != null) {
        _addResult('✓ Authenticated user: ${user.email}');
        _addResult('✓ User UID: ${user.uid}');
      } else {
        _addResult('✗ No authenticated user found');
        _addResult('Please log in first');
      }
    } catch (e) {
      _addResult('✗ Authentication test failed: $e');
    } finally {
      setState(() => _isTesting = false);
    }
  }
  
  Future<void> _testFirestoreConnection() async {
    setState(() => _isTesting = true);
    _addResult('Testing Firestore connection...');
    
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _addResult('✗ Cannot test Firestore - not authenticated');
        setState(() => _isTesting = false);
        return;
      }
      
      // Try to read from a collection
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('test')
          .limit(1)
          .get();
      
      _addResult('✓ Firestore connection successful');
      _addResult('✓ User document accessible');
      
    } catch (e) {
      _addResult('✗ Firestore connection failed: $e');
    } finally {
      setState(() => _isTesting = false);
    }
  }
  
  Future<void> _forceLogout() async {
    _addResult('Forcing logout for testing...');
    try {
      await FirebaseAuth.instance.signOut();
      _addResult('✓ Successfully logged out');
      _addResult('App should now redirect to login screen');
    } catch (e) {
      _addResult('✗ Logout failed: $e');
    }
  }
  
  Future<void> _testDataSaving() async {
    setState(() => _isTesting = true);
    _addResult('Testing data saving capability...');
    
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _addResult('✗ Cannot test data saving - not authenticated');
        setState(() => _isTesting = false);
        return;
      }
      
      // Try to save a test document
      final testDoc = {
        'testField': 'testValue',
        'timestamp': FieldValue.serverTimestamp(),
        'userId': user.uid,
      };
      
      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('test_entries')
          .add(testDoc);
      
      _addResult('✓ Data saving successful');
      _addResult('✓ Document ID: ${docRef.id}');
      
      // Try to read it back
      final savedDoc = await docRef.get();
      if (savedDoc.exists) {
        _addResult('✓ Data retrieval successful');
        _addResult('✓ Saved data: ${savedDoc.data()}');
      }
      
      // Clean up test data
      await docRef.delete();
      _addResult('✓ Test data cleaned up');
      
    } catch (e) {
      _addResult('✗ Data saving test failed: $e');
    } finally {
      setState(() => _isTesting = false);
    }
  }
}