import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'core/constants.dart';
import 'core/kiosk_state.dart';
import 'core/intent_handler.dart';
import 'voice/tts_service.dart';
import 'screens/idle_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/events_screen.dart';
import 'screens/location_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KioskState()),
        ChangeNotifierProvider(create: (_) => TtsService()),
      ],
      child: MaterialApp(
        title: 'AI Voice Kiosk',
        theme: ThemeData(
          primarySwatch: Colors.green,
          fontFamily: 'Roboto',
        ),
        debugShowCheckedModeBanner: false,
        home: const KioskHome(),
      ),
    );
  }
}

class KioskHome extends StatefulWidget {
  const KioskHome({Key? key}) : super(key: key);

  @override
  State<KioskHome> createState() => _KioskHomeState();
}

class _KioskHomeState extends State<KioskHome> {
  late IntentHandler _intentHandler;
  bool _isInitialized = false;
  bool _voiceAvailable = false;
  Process? _listenerProcess;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    final kioskState = Provider.of<KioskState>(context, listen: false);
    _intentHandler = IntentHandler(kioskState);

    setState(() { _isInitialized = true; });

    // Init TTS
    try {
      final ttsService = Provider.of<TtsService>(context, listen: false);
      await ttsService.initialize();
      print('✅ TTS initialized');
    } catch (e) {
      print('⚠️ TTS error: $e');
    }

    // Create listener script
    await _createListenerScript();

    // Start voice listener
    _voiceAvailable = await _checkAndStartListener();

    if (_voiceAvailable) {
      print('✅ Voice listener started!');
      kioskState.setListening(true);
    } else {
      print('❌ Voice NOT available');
      kioskState.setStatusMessage('Voice not available - UI only mode');
    }

    if (mounted) setState(() {});
  }

  Future<void> _createListenerScript() async {
    final scriptContent = r'''
Add-Type -AssemblyName System.Speech

try {
    $recognizer = New-Object System.Speech.Recognition.SpeechRecognitionEngine
    $recognizer.SetInputToDefaultAudioDevice()
    
    $choices = New-Object System.Speech.Recognition.Choices
    
    # ===== SCHEDULE =====
    $choices.Add("BSIT three one")
    $choices.Add("BSIT three two")
    $choices.Add("BSIT two one")
    $choices.Add("BSIT two two")
    $choices.Add("BSIT one one")
    $choices.Add("BSIT one two")
    $choices.Add("BSCS three one")
    $choices.Add("BSCS three two")
    $choices.Add("BSCS two one")
    $choices.Add("BSCS two two")
    $choices.Add("BSCS one one")
    $choices.Add("BSCS one two")
    $choices.Add("BSECED three")
    $choices.Add("BSECED two")
    $choices.Add("BSECED one")
    $choices.Add("schedule")
    
    # ===== LOCATION =====
    $choices.Add("classroom one")
    $choices.Add("classroom two")
    $choices.Add("classroom three")
    $choices.Add("classroom four")
    $choices.Add("classroom five")
    $choices.Add("classroom six")
    $choices.Add("MAC lab")
    $choices.Add("location")
    
    # ===== EVENTS =====
    $choices.Add("events")
    
    # ===== ABOUT =====
    $choices.Add("about")
    $choices.Add("dean of administrator")
    $choices.Add("dean administrator")
    $choices.Add("dean of BSIT")
    $choices.Add("dean BSIT")
    $choices.Add("dean of BSCS")
    $choices.Add("vision mission")
    $choices.Add("vision and mission")
    $choices.Add("core values")
    
    # ===== NAVIGATION =====
    $choices.Add("back")
    $choices.Add("exit")
    
    $grammarBuilder = New-Object System.Speech.Recognition.GrammarBuilder($choices)
    $grammar = New-Object System.Speech.Recognition.Grammar($grammarBuilder)
    $recognizer.LoadGrammar($grammar)
    
    $recognizer.InitialSilenceTimeout = [System.TimeSpan]::FromSeconds(5)
    
    Write-Output "READY"
    [Console]::Out.Flush()
    
    while ($true) {
        try {
            $result = $recognizer.Recognize([System.TimeSpan]::FromSeconds(10))
            
            if ($result -and $result.Text) {
                $text = $result.Text.Trim()
                $confidence = [math]::Round($result.Confidence * 100, 0)
                Write-Output "$text|$confidence"
                [Console]::Out.Flush()
            }
        } catch {}
    }
} catch {
    Write-Output "FATAL: $($_.Exception.Message)"
    [Console]::Out.Flush()
} finally {
    if ($recognizer) { $recognizer.Dispose() }
}
''';

    final scriptFile = File('assets/listen.ps1');
    await scriptFile.writeAsString(scriptContent);
    print('✅ Listener script written');
  }

  Future<bool> _checkAndStartListener() async {
    try {
      _listenerProcess = await Process.start('powershell', [
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', 'assets\\listen.ps1'
      ]);

      _listenerProcess!.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
        final trimmed = line.trim();
        if (trimmed == 'READY') { print('✅ Listener READY!'); return; }
        if (trimmed.startsWith('ERROR') || trimmed.startsWith('FATAL')) { print('❌ $trimmed'); return; }
        if (trimmed.isNotEmpty && !trimmed.startsWith('[')) {
          final parts = trimmed.split('|');
          print('🎤 "${parts[0]}" (${parts.length > 1 ? parts[1] : 0}%)');
          _handleVoiceCommand(parts[0]);
        }
      });

      await Future.delayed(const Duration(seconds: 3));
      return _listenerProcess != null;
    } catch (e) {
      print('❌ $e');
      return false;
    }
  }

  Future<void> _handleVoiceCommand(String command) async {
    final kioskState = Provider.of<KioskState>(context, listen: false);
    kioskState.setLastCommand(command);
    await _intentHandler.processCommand(command);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        body: const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen)),
      );
    }

    return Consumer<KioskState>(
      builder: (context, kioskState, child) {
        Widget screen;
        switch (kioskState.currentScreen) {
          case KioskScreen.idle:
            screen = const IdleScreen();
            break;
          case KioskScreen.schedule:
            screen = const ScheduleScreen();
            break;
          case KioskScreen.events:
            screen = const EventsScreen();  // ✅ FIXED!
            break;
          case KioskScreen.location:
            screen = const LocationScreen();
            break;
          case KioskScreen.about:
            screen = const AboutScreen();
            break;
        }
        return screen;
      },
    );
  }

  @override
  void dispose() {
    _listenerProcess?.kill();
    super.dispose();
  }
}