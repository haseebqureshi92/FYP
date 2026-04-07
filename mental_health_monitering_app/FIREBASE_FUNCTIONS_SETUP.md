# Firebase Functions API Gateway Setup Guide

## Overview
This guide explains how to set up Firebase Functions as an API gateway to bypass CORS restrictions and enable Gemini API access from web browsers.

## Prerequisites
- Firebase CLI installed (`npm install -g firebase-tools`)
- Node.js 18+ installed
- Firebase project created
- Flutter project with Firebase configured

## Setup Steps

### 1. Install Firebase CLI and Login
```bash
npm install -g firebase-tools
firebase login
```

### 2. Initialize Firebase Functions
```bash
cd functions
npm install
```

### 3. Configure Environment Variables
Set your Gemini API key:
```bash
firebase functions:config:set gemini.api_key="YOUR_GEMINI_API_KEY_HERE"
```

For local development, create a `.env` file in the functions directory:
```env
GEMINI_API_KEY=YOUR_GEMINI_API_KEY_HERE
```

### 4. Deploy Firebase Functions
```bash
# Test locally first
firebase emulators:start

# Deploy to production
firebase deploy --only functions
```

### 5. Update Flutter Configuration

Add to your `lib/config/api_keys.dart`:
```dart
class ApiKeys {
  // Existing keys...
  
  // Firebase Functions Gateway
  static const String functionsRegion = 'us-central1';
  static const String projectId = 'YOUR_FIREBASE_PROJECT_ID';
  
  // Gateway endpoints
  static const String gatewayBaseUrl = 'https://$functionsRegion-$projectId.cloudfunctions.net';
}
```

### 6. Update Service Implementation

Modify your Gemini service to use the Firebase Functions gateway:

```dart
// In lib/services/gemini_service.dart
import 'package:cloud_functions/cloud_functions.dart';

class GeminiService {
  static final FirebaseFunctions _functions = FirebaseFunctions.instance;
  
  // For local testing
  static void initializeForDevelopment() {
    _functions.useFunctionsEmulator('localhost', 5001);
  }
  
  // For production
  static void initializeForProduction() {
    // No emulator needed - uses production functions
  }
  
  Future<Map<String, dynamic>?> getSimpleResponse(String message) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('geminiProxy');
      
      final response = await callable.call({
        'prompt': message,
      });
      
      return {
        'success': true,
        'response': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}
```

## Available Endpoints

### Firebase Function Endpoints:
- `geminiProxy` - Main Gemini API proxy
- `api` - Express app with multiple routes
- `healthCheck` - Health monitoring endpoint

### API Routes (via Express app):
- `POST /gemini/generate-content` - Content generation
- `POST /gemini/analyze-emotions` - Emotion analysis
- `POST /gemini/analyze-stress` - Stress analysis
- `GET /health` - Health check

## Testing

### Local Testing:
```bash
# Start Firebase emulators
firebase emulators:start

# Test with curl
curl -X POST http://localhost:5001/YOUR_PROJECT_ID/us-central1/geminiProxy \
  -H "Content-Type: application/json" \
  -d '{"prompt": "Hello, test message"}'
```

### Production Testing:
```bash
# After deployment, test the live endpoint
curl -X POST https://us-central1-YOUR_PROJECT_ID.cloudfunctions.net/geminiProxy \
  -H "Content-Type: application/json" \
  -d '{"prompt": "Hello, production test"}'
```

## Security Considerations

1. **Rate Limiting**: Built-in rate limiting (100 requests per 15 minutes per IP)
2. **API Key Protection**: Keys stored securely in Firebase Functions config
3. **CORS**: Enabled for all origins (adjust as needed)
4. **Timeout**: 30-second timeout for API calls

## Troubleshooting

### Common Issues:

1. **Function deployment fails**:
   - Check Node.js version (must be 18+)
   - Verify Firebase project setup
   - Check billing enabled for Cloud Functions

2. **CORS errors persist**:
   - Verify Firebase Functions are deployed
   - Check function region matches your configuration
   - Confirm proper initialization in Flutter app

3. **API key errors**:
   - Verify `firebase functions:config:set` command
   - Check environment variables in local development
   - Confirm API key validity

### Debug Commands:
```bash
# View function logs
firebase functions:log

# Test function locally
firebase functions:shell

# Check deployment status
firebase deploy --only functions --debug
```

## Benefits of This Approach

✅ **Bypasses CORS restrictions**
✅ **Centralized API management**  
✅ **Built-in rate limiting and security**
✅ **Easy scaling and monitoring**
✅ **Works seamlessly with Flutter web**
✅ **Maintains all existing functionality**

This solution transforms your web app from having CORS-blocked API calls to having full access to all Gemini AI features through a secure, managed gateway.