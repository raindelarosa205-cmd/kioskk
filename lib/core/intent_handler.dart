import 'dart:convert';
import 'package:flutter/services.dart';
import '../core/constants.dart';
import '../core/kiosk_state.dart';

class IntentHandler {
  final KioskState kioskState;

  IntentHandler(this.kioskState);

  // ── SHORT spoken format → full section code ────────────────
  static const Map<String, String> _shortToSection = {
    'bsit three one'   : 'BSIT 3-Y1-1',
    'bsit three two'   : 'BSIT 3-Y1-2',
    'bsit two one'     : 'BSIT 2-Y1-1',
    'bsit two two'     : 'BSIT 2-Y1-2',
    'bsit one one'     : 'BSIT 1-Y1-1',
    'bsit one two'     : 'BSIT 1-Y1-2',
    'bscs three one'   : 'BSCS 3-Y1-1',
    'bscs three two'   : 'BSCS 3-Y1-2',
    'bscs two one'     : 'BSCS 2-Y1-1',
    'bscs two two'     : 'BSCS 2-Y1-2',
    'bscs one one'     : 'BSCS 1-Y1-1',
    'bscs one two'     : 'BSCS 1-Y1-2',
    'bseced three'     : 'BSECED 3-Y1-1',
    'bseced two'       : 'BSECED 2-Y1-1',
    'bseced one'       : 'BSECED 1-Y1-1',
  };

  static const Map<String, String> _spokenToClassroom = {
    'classroom one'   : 'CL1',
    'classroom two'   : 'CL2',
    'classroom three' : 'CL3',
    'classroom four'  : 'CL4',
    'classroom five'  : 'CL5',
    'classroom six'   : 'CL6',
    'mac lab'         : 'MAC LAB',
  };

  Future<void> processCommand(String command) async {
    final lower = command.toLowerCase().trim();
    print('🎤 Processing: "$lower"');

    // Exit always works
    if (_isExit(lower)) {
      print('🚪 Exit to idle');
      kioskState.returnToIdle();
      return;
    }

    // Allow switching sections while in schedule screen
    if (kioskState.currentScreen == KioskScreen.schedule) {
      if (_isScheduleIntent(lower)) {
        print('🔄 Switching to new section...');
        await _handleSchedule(lower);
        return;
      }
      print('⚠️ In schedule – waiting for exit or new section');
      return;
    }

    // Allow switching topics while in about screen
    if (kioskState.currentScreen == KioskScreen.about) {
      if (_isAboutIntent(lower)) {
        print('🔄 Switching to new topic...');
        await _handleAbout(lower);
        return;
      }
      print('⚠️ In about – waiting for exit or new topic');
      return;
    }

    // For other screens, only exit works
    if (kioskState.currentScreen != KioskScreen.idle) {
      print('⚠️ In module – waiting for exit');
      return;
    }

    // Route from idle screen
    if (_isScheduleIntent(lower))      await _handleSchedule(lower);
    else if (_isEventsIntent(lower))   await _handleEvents();
    else if (_isLocationIntent(lower)) await _handleLocation(lower);
    else if (_isAboutIntent(lower))    await _handleAbout(lower);
    else {
      print('❓ Unknown: "$lower"');
      kioskState.setStatusMessage('Sorry, I didn\'t understand that.');
    }
  }

  bool _isExit(String c) => c == 'exit' || c == 'back';
  bool _isScheduleIntent(String c) => c == 'schedule' || c.contains('bsit') || c.contains('bscs') || c.contains('bseced');
  bool _isEventsIntent(String c) => c.contains('event');
  bool _isLocationIntent(String c) => c.contains('classroom') || c == 'location' || c.contains('mac lab');
  bool _isAboutIntent(String c) {
    return c.contains('about') || 
           c.contains('dean') || 
           c.contains('vision') || 
           c.contains('mission') ||
           c.contains('core values') ||
           c.contains('information');
  }

  Future<void> _handleSchedule(String command) async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/schedules.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      final List schedules = data['schedules'];

      final section = _extractSection(command);

      if (section == null) {
        print('📋 No section – showing list');
        kioskState.setCurrentData({'showList': true, 'schedules': schedules});
        kioskState.setScreen(KioskScreen.schedule);
        kioskState.setStatusMessage('Say a section');
        return;
      }

      final match = schedules.firstWhere(
        (s) => s['section'].toString() == section,
        orElse: () => null,
      );

      if (match != null) {
        kioskState.setCurrentData(match);
        kioskState.setScreen(KioskScreen.schedule);
        kioskState.setStatusMessage('Showing ${match["section"]}');
        print('✅ Schedule: ${match["section"]}');
      } else {
        print('❌ Section not found: $section');
        kioskState.setStatusMessage('Section not found: $section');
      }
    } catch (e) {
      print('❌ Schedule error: $e');
      kioskState.setStatusMessage('Error loading schedule');
    }
  }

  String? _extractSection(String command) {
    for (final entry in _shortToSection.entries) {
      if (command.contains(entry.key)) {
        print('✅ Matched short: "${entry.key}" → ${entry.value}');
        return entry.value;
      }
    }
    return null;
  }

  Future<void> _handleEvents() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/events.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      kioskState.setCurrentData(data);
      kioskState.setScreen(KioskScreen.events);
      kioskState.setStatusMessage('Showing campus events');
      print('✅ Events loaded');
    } catch (e) {
      print('❌ Events error: $e');
    }
  }

  Future<void> _handleLocation(String command) async {
    final classroom = _extractClassroom(command);
    if (classroom != null) {
      kioskState.setCurrentData({'classroom': classroom});
      kioskState.setScreen(KioskScreen.location);
      kioskState.setStatusMessage('Showing $classroom');
      print('✅ Location: $classroom');
    } else {
      kioskState.setCurrentData({'classroom': ''});
      kioskState.setScreen(KioskScreen.location);
      kioskState.setStatusMessage('Showing map');
      print('✅ General map');
    }
  }

  String? _extractClassroom(String command) {
    for (final entry in _spokenToClassroom.entries) {
      if (command.contains(entry.key)) {
        print('✅ Classroom: ${entry.value}');
        return entry.value;
      }
    }
    return null;
  }

  Future<void> _handleAbout(String command) async {
    try {
      // Load about data from JSON
      final String jsonString = await rootBundle.loadString('assets/data/about.json');
      final Map<String, dynamic> aboutData = json.decode(jsonString);
      
      // Determine which topic based on command
      final topic = _extractAboutTopic(command);
      
      if (topic == null) {
        // Show main menu
        kioskState.setCurrentData(aboutData);
        kioskState.setScreen(KioskScreen.about);
        kioskState.setStatusMessage('About OLFU');
        print('✅ About main menu');
        return;
      }

      // Show specific topic
      final data = Map<String, dynamic>.from(aboutData);
      data['topic'] = topic;
      
      kioskState.setCurrentData(data);
      kioskState.setScreen(KioskScreen.about);
      kioskState.setStatusMessage(_getTopicDisplayName(topic));
      print('✅ About topic: $topic');
      
    } catch (e) {
      print('❌ About error: $e');
      kioskState.setStatusMessage('Error loading information');
    }
  }

  String? _extractAboutTopic(String command) {
    if (command.contains('dean of administrator') || command.contains('dean administrator')) {
      return 'dean_admin';
    }
    if (command.contains('dean of bsit') || command.contains('dean bsit') || command.contains('dean of bscs')) {
      return 'dean_bsit';
    }
    if (command.contains('vision mission') || command.contains('vision and mission')) {
      return 'vision_mission';
    }
    if (command.contains('core values')) {
      return 'core_values';
    }
    return null; // Show main menu
  }

  String _getTopicDisplayName(String topic) {
    switch (topic) {
      case 'dean_admin': return 'Dean of Administrator';
      case 'dean_bsit': return 'Dean of BSIT and BSCS';
      case 'vision_mission': return 'Vision & Mission';
      case 'core_values': return 'Core Values';
      default: return 'About OLFU';
    }
  }
}