import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:async';

class SpeechService extends ChangeNotifier {
  stt.SpeechToText? _speech;
  bool _isAvailable = false;
  bool _isListening = false;
  String _lastWords = '';
  String _error = '';
  int _initAttempts = 0;
  static const int maxInitAttempts = 3;

  bool get isAvailable => _isAvailable;
  bool get isListening => _isListening;
  String get lastWords => _lastWords;
  String get error => _error;

  Future<void> initialize() async {
    try {
      print('🎤 [Speech] Initializing (attempt ${_initAttempts + 1})...');
      _speech = stt.SpeechToText();
      
      _isAvailable = await _speech!.initialize(
        onError: (error) {
          print('❌ [Speech] Error: ${error.errorMsg}');
          _error = error.errorMsg;
          _isListening = false;
          notifyListeners();
        },
        onStatus: (status) {
          print('🎤 [Speech] Status: $status');
          
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
            notifyListeners();
          }
          
          if (status == 'listening') {
            _isListening = true;
            notifyListeners();
          }
        },
        debugLogging: true,
        finalTimeout: const Duration(seconds: 5),
      );

      if (_isAvailable) {
        print('✅ [Speech] Initialized successfully');
        
        // List available locales
        final locales = await _speech!.locales();
        print('🌍 [Speech] Available locales: ${locales.length}');
        
        // Check permission
        final hasPermission = await _speech!.hasPermission;
        print('🎤 [Speech] Has permission: $hasPermission');
        
        if (!hasPermission) {
          print('⚠️ [Speech] No microphone permission!');
          _error = 'No microphone permission';
          _isAvailable = false;
        }
      } else {
        print('❌ [Speech] Not available on this device');
        _error = 'Speech not available';
        
        // Retry logic
        if (_initAttempts < maxInitAttempts) {
          _initAttempts++;
          await Future.delayed(const Duration(seconds: 2));
          return initialize();
        }
      }
      
      notifyListeners();
    } catch (e) {
      print('❌ [Speech] Exception: $e');
      _error = 'Init failed: $e';
      _isAvailable = false;
      notifyListeners();
      
      // Retry
      if (_initAttempts < maxInitAttempts) {
        _initAttempts++;
        await Future.delayed(const Duration(seconds: 2));
        return initialize();
      }
    }
  }

  Future<void> startListening(Function(String) onResult) async {
    if (!_isAvailable) {
      print('❌ [Speech] Cannot start - not available');
      return;
    }

    if (_speech == null) {
      print('❌ [Speech] Speech object is null');
      return;
    }

    if (_isListening) {
      print('⚠️ [Speech] Already listening');
      return;
    }

    try {
      _lastWords = '';
      _error = '';
      
      print('🎤 [Speech] Starting to listen...');
      
      await _speech!.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          
          if (result.finalResult) {
            print('✅ [Speech] Final: "$_lastWords" (confidence: ${result.confidence})');
            
            if (_lastWords.isNotEmpty) {
              onResult(_lastWords);
            }
          } else {
            print('🎤 [Speech] Partial: "$_lastWords"');
          }
          
          notifyListeners();
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        onSoundLevelChange: (level) {
          // Debug: show sound levels
          if (level > 0) {
            print('🔊 [Speech] Sound level: $level');
          }
        },
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
      );

      _isListening = true;
      print('🎤 [Speech] Listening started');
      notifyListeners();
      
    } catch (e) {
      print('❌ [Speech] Listen error: $e');
      _error = 'Listen failed: $e';
      _isListening = false;
      notifyListeners();
    }
  }

  void stopListening() {
    if (_speech != null && _isListening) {
      _speech!.stop();
      _isListening = false;
      print('🎤 [Speech] Stopped');
      notifyListeners();
    }
  }

  void cancel() {
    if (_speech != null && _isListening) {
      _speech!.cancel();
      _isListening = false;
      _lastWords = '';
      print('🎤 [Speech] Cancelled');
      notifyListeners();
    }
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}