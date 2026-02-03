import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/kiosk_state.dart';

class IdleScreen extends StatefulWidget {
  const IdleScreen({Key? key}) : super(key: key);

  @override
  State<IdleScreen> createState() => _IdleScreenState();
}

class _IdleScreenState extends State<IdleScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final bool isListening = kioskState.isListening;

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // School Logo
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppConstants.primaryGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.primaryGreen.withOpacity(0.3),
                    blurRadius: 16,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.school, size: 56, color: Colors.white),
            ),

            const SizedBox(height: 20),

            const Text('AI Voice Kiosk', style: AppConstants.headerStyle),

            const SizedBox(height: 4),

            Text(
              AppConstants.buildingName,
              style: AppConstants.subtitleStyle.copyWith(fontSize: 18),
            ),

            const SizedBox(height: 30),

            // Mic icon with pulse
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: isListening ? _pulseAnimation.value : 1.0,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isListening
                          ? AppConstants.primaryGreen
                          : AppConstants.lightGreen.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isListening ? Icons.mic : Icons.mic_none,
                      size: 44,
                      color: isListening ? Colors.white : AppConstants.primaryGreen,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Status
            Text(
              kioskState.statusMessage,
              style: AppConstants.titleStyle,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            // Last command bubble
            if (kioskState.lastCommand.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppConstants.cardColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppConstants.lightGreen, width: 2),
                ),
                child: Text(
                  '"${kioskState.lastCommand}"',
                  style: AppConstants.bodyStyle.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppConstants.primaryGreen,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 24),

            // Help card
            Container(
              width: 420,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppConstants.cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text('Try saying:', style: AppConstants.titleStyle),
                  const SizedBox(height: 8),
                  _buildCommandExample('📅 "What is the schedule of BSIT?"'),
                  _buildCommandExample('🎉 "Show campus events"'),
                  _buildCommandExample('📍 "Where is CL3"'),
                  _buildCommandExample('ℹ️ "Tell me about the school"'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Listening pill
            if (isListening)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConstants.primaryGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fiber_manual_record, color: Colors.red, size: 10),
                    SizedBox(width: 6),
                    Text('Listening...', style: TextStyle(color: Colors.white, fontSize: 14)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandExample(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text(text, style: AppConstants.bodyStyle.copyWith(fontSize: 15), textAlign: TextAlign.center),
    );
  }
}