class ApiKeys {
  // OpenAI API Key - Replace with your actual API key
  // Get your key from https://platform.openai.com/api-keys
  static const String openAiKey = String.fromEnvironment('OPENAI_API_KEY', defaultValue: 'YOUR_OPENAI_API_KEY_HERE');
  
  // Google Gemini API Key - Replace with your actual API key
  // Get your key from https://makersuite.google.com/app/apikey
  static const String geminiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'AIzaSyA0Kz5-N6y9kKXcAPtBNPpoUHRoV6brqS8');
  
  // Model to use
  static const String openAiModel = 'gpt-3.5-turbo';
  static const String geminiModel = 'models/gemini-pro';
}