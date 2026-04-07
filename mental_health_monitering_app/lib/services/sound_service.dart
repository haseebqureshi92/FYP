// Sound Service for Wellness Features
// This service provides audio playback capabilities for meditation, breathing exercises, and relaxation sounds

import 'package:audioplayers/audioplayers.dart';




class SoundService {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isPlaying = false;
  static String? _currentSound;

  // Play a sound based on type
  static Future<void> playSound(String soundName) async {
    try {
      // Stop any currently playing sound
      if (_isPlaying) {
        await _audioPlayer.stop();
      }

      // Set the current sound
      _currentSound = soundName;

      // Play the appropriate sound based on type
      String soundPath;
      switch (soundName) {
        case 'nature_forest':
          soundPath = 'sounds/nature_forest.mp3';
          break;
        case 'white_noise':
          soundPath = 'sounds/white_noise.mp3';
          break;
        case 'binaural_beats':
          soundPath = 'sounds/binaural_beats.mp3';
          break;
        case 'breathing_in':
          soundPath = 'sounds/breathing_in.mp3';
          break;
        case 'meditation_complete':
          soundPath = 'sounds/beep.wav';
          break;
        case 'guided_meditation':
          soundPath = 'sounds/nature_forest.mp3';
          break;
        default:
          soundPath = 'sounds/beep.wav';
      }
      
      await _audioPlayer.play(AssetSource(soundPath));
      
      _isPlaying = true;
      
      // Don't automatically reset - let user control playback
    } catch (e) {
      // Error handling without print statement to avoid production warnings
    }
  }

  // Stop currently playing sound
  static Future<void> stopSound() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      _currentSound = null;
    } catch (e) {
      // Error handling without print statement to avoid production warnings
    }
  }

  // Check if sound is currently playing
  static bool isPlaying() {
    return _isPlaying;
  }

  // Get current playing sound
  static String? getCurrentSound() {
    return _currentSound;
  }

  // Dispose of the audio player
  static void dispose() {
    _audioPlayer.dispose();
  }
}