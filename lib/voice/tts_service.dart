import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService extends ChangeNotifier {
  late FlutterTts _flutterTts;
  bool _isSpeaking = false;

  bool get isSpeaking => _isSpeaking;

  Future<void> initialize() async {
    _flutterTts = FlutterTts();

    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5); // Normal speed
    await _flutterTts.setVolume(1.0); // Max volume
    await _flutterTts.setPitch(1.0); // Normal pitch

    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
      print('🔊 TTS started');
      notifyListeners();
    });

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      print('🔊 TTS completed');
      notifyListeners();
    });

    _flutterTts.setErrorHandler((msg) {
      _isSpeaking = false;
      print('❌ TTS error: $msg');
      notifyListeners();
    });

    print('✅ TTS initialized');
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    try {
      await _flutterTts.speak(text);
      print('🔊 Speaking: $text');
    } catch (e) {
      print('❌ TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      _isSpeaking = false;
      print('🔊 TTS stopped');
      notifyListeners();
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
