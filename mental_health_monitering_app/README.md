# Mental Health Monitoring Application

## Overview
The Mental Health Monitoring Application is a comprehensive digital wellness platform designed to support users in managing their mental health and wellbeing. Built with Flutter, the application combines evidence-based therapeutic techniques with advanced AI-powered insights to provide personalized mental health support.

## Key Improvements
We have recently redesigned the application to address duplicate features and inconsistent UI design, resulting in:

- **Consolidated Features**: Eliminated duplicate functionality across journal, mood tracking, and AI chatbot screens
- **Unified Design System**: Implemented a consistent AppTheme with vibrant colors and modern styling
- **Improved UX**: Enhanced user experience with consistent navigation and visual hierarchy
- **Modern UI**: All screens now feature colorful, contemporary design aesthetics
- **Production Ready**: Removed debug print statements and deprecated API usage for stable release

## Features

### Core Features
- **Mood Tracking**: Track emotional states with advanced features like image attachment, emotion tagging, activity tracking, and trigger identification
- **AI Chatbot**: Intelligent chatbot with multi-AI service integration (Gemini, OpenAI, Claude, local models) and intelligent routing
- **Gratitude Journaling**: Advanced journaling with sentiment analysis and emotional insights
- **Assessments**: Mental health questionnaires and personality tests

### AI-Powered Features
- **Emotion Analysis**: Advanced sentiment analysis and emotional trend identification
- **Pattern Recognition**: Behavioral pattern detection and correlation analysis
- **AI Insights Dashboard**: Comprehensive AI-powered insights and recommendations
- **Predictive Modeling**: Wellness predictions and risk assessment

### Wellness Features
- **BMI Calculator**: Physical health metrics tracking
- **Meditation**: Guided meditation sessions
- **Breathing Exercises**: Clinically-validated breathing techniques
- **Goal Tracking**: Personal wellness goal management

### Islamic Guidance Features
- **Quranic Verses**: Daily verses with translations and audio recitation
- **Prayer Times**: Location-based accurate prayer times
- **Islamic Guidance**: Islamic perspectives on mental health and wellbeing

### Data Privacy & Security
- **End-to-End Encryption**: Secure data transmission
- **Privacy Controls**: User consent management and data anonymization
- **GDPR Compliance**: Responsible data handling practices

## Technical Architecture

### Frontend
- **Framework**: Flutter (Dart)
- **UI Components**: Material Design with AppTheme customization
- **Animations**: flutter_animate package
- **Fonts**: Google Fonts
- **Production Ready**: All deprecated APIs replaced with current alternatives

### Backend
- **Database**: Firebase Firestore
- **Authentication**: Firebase Auth
- **Storage**: Firebase Storage

### AI Integration
- **Multiple AI Services**: Google Gemini, OpenAI, Anthropic Claude, Local Models
- **Intelligent Routing**: Content-aware AI service selection
- **Local Models**: Self-training AI models for privacy

### Code Quality
- **Debug Print Removal**: All production code is free of print statements
- **Deprecated API Fixes**: Replaced deprecated methods with current alternatives
- **Error Handling**: Proper error handling using debugPrint for development and silent fallbacks

## UI/UX Design System

### AppTheme Design
The application implements a comprehensive AppTheme design system:

#### Color Palette
- **Primary**: Vibrant Purple (#6A1B9A)
- **Secondary**: Vibrant Cyan (#00BCD4)
- **Accent**: Vibrant Orange (#FF9800)
- **Success**: Vibrant Green (#4CAF50)
- **Warning**: Vibrant Yellow (#FFEB3B)
- **Error**: Vibrant Red (#F44336)
- **Info**: Vibrant Blue (#2196F3)

#### Consistent Components
- `AppTheme.buildVibrantGradientCard`: Unified gradient card design
- `AppTheme.buildModernButton`: Standardized button styling
- Consistent typography with Google Fonts
- Smooth animations using flutter_animate

### Design Principles
- **Accessibility**: Multi-language support (English/Urdu)
- **User-Friendly**: Intuitive navigation and clear visual hierarchy
- **Therapeutic**: Calming color schemes and smooth animations
- **Consistency**: Unified design system across all screens

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Firebase account with configured project
- API keys for AI services (optional)

### Dependencies
The application uses the following key packages:
- firebase_core: ^3.10.0
- firebase_auth: ^5.3.3
- cloud_firestore: ^5.5.0
- google_fonts: ^6.1.0
- flutter_animate: ^4.2.0
- fl_chart: ^0.63.0
- http: ^1.1.0
- pdf: ^3.11.3
- printing: ^5.14.2
- image_picker: ^1.0.4
- firebase_storage: ^12.3.4
- Other dependencies as listed in pubspec.yaml

### Setup
1. Clone the repository
2. Run `flutter pub get`
3. Configure Firebase by running `flutterfire configure`
4. Add your AI service API keys to `lib/config/api_keys.dart`
5. Run `flutter run`

### Configuration
The application uses Firebase for backend services. Make sure to configure:
- Firebase Authentication
- Firestore Database
- Firebase Storage (for image uploads)

## Screenshots
*Note: The application now features consistent, vibrant UI design across all screens*

## Contributing
We welcome contributions to enhance the application. Please fork the repository and submit pull requests with your improvements.

## License
This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments
- Google for Flutter framework
- Firebase for backend services
- Google Gemini for AI capabilities
- Community resources for mental health support information

## Future Enhancements
- Advanced analytics and pattern recognition
- Community features and peer support
- Health app integrations
- Additional language support
- Enhanced offline functionality