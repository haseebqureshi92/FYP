# Setting up Gemini API for MindMate Assistant

To enable the generative text functionality in the MindMate Assistant, you need to configure your Google Gemini API key.

## Getting Your Gemini API Key

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click on "Get API Key" or "Create API Key"
4. Copy your API key

## Configuring the API Key

You have two options to configure your API key:

### Option 1: Environment Variable (Recommended)
Set the `GEMINI_API_KEY` environment variable:

**On Windows (Command Prompt):**
```
set GEMINI_API_KEY=your_actual_api_key_here
flutter run
```

**On Windows (PowerShell):**
```
$env:GEMINI_API_KEY="your_actual_api_key_here"
flutter run
```

### Option 2: Direct Code Update
Update the `api_keys.dart` file directly:

1. Navigate to `lib/config/api_keys.dart`
2. Replace `'YOUR_GEMINI_API_KEY_HERE'` with your actual API key:
   ```dart
   static const String geminiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'your_actual_api_key_here');
   ```

## Running the App
After setting up your API key, run the app:

```
flutter run
```

## Troubleshooting
- Make sure your API key is valid and has not exceeded usage limits
- Ensure you have internet connectivity
- Check that the Gemini API is enabled in your Google Cloud project
- If using environment variables, make sure they are set before running the flutter command

The MindMate Assistant will now generate text using the Gemini AI when you have properly configured your API key.