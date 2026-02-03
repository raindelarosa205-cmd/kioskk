import 'package:flutter/foundation.dart';

enum KioskScreen {
  idle,
  schedule,
  events,
  location,
  about,
}

class KioskState extends ChangeNotifier {
  KioskScreen _currentScreen = KioskScreen.idle;
  bool _isListening = false;
  String _lastCommand = '';
  String _statusMessage = 'Say something...';
  Map<String, dynamic>? _currentData;

  KioskScreen get currentScreen => _currentScreen;
  bool get isListening => _isListening;
  String get lastCommand => _lastCommand;
  String get statusMessage => _statusMessage;
  Map<String, dynamic>? get currentData => _currentData;

  void setScreen(KioskScreen screen) {
    _currentScreen = screen;
    notifyListeners();
  }

  void setListening(bool listening) {
    _isListening = listening;
    _statusMessage = listening ? 'Listening...' : 'Say something...';
    notifyListeners();
  }

  void setLastCommand(String command) {
    _lastCommand = command;
    notifyListeners();
  }

  void setStatusMessage(String message) {
    _statusMessage = message;
    notifyListeners();
  }

  void setCurrentData(Map<String, dynamic>? data) {
    _currentData = data;
    notifyListeners();
  }

  void returnToIdle() {
    _currentScreen = KioskScreen.idle;
    _currentData = null;
    _statusMessage = 'Say something...';
    notifyListeners();
  }

  void reset() {
    _currentScreen = KioskScreen.idle;
    _isListening = false;
    _lastCommand = '';
    _statusMessage = 'Say something...';
    _currentData = null;
    notifyListeners();
  }
}
