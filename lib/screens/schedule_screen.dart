import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/kiosk_state.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final data = kioskState.currentData;

    // Two modes: list picker OR single-section table
    if (data != null && data['showList'] == true) {
      return _ScheduleListView(schedules: data['schedules'] as List? ?? []);
    }
    return _ScheduleTableView(scheduleData: data);
  }
}

// ─── LIST VIEW – shows all sections grouped by course ────────────────────────
class _ScheduleListView extends StatelessWidget {
  final List schedules;
  const _ScheduleListView({required this.schedules, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final bool isListening = kioskState.isListening;

    // Group by course
    final Map<String, List> grouped = {};
    for (final s in schedules) {
      final course = (s['course'] ?? 'Other').toString();
      grouped.putIfAbsent(course, () => []).add(s);
    }

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_today, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 18),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Schedules', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                        Text('Say a section – e.g. "schedule of BSIT three Y one one"',
                            style: TextStyle(fontSize: 15, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Scrollable section list, grouped by course
              Expanded(
                child: ListView.builder(
                  itemCount: grouped.length,
                  itemBuilder: (ctx, groupIdx) {
                    final course = grouped.keys.elementAt(groupIdx);
                    final sections = grouped[course]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Course header pill
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8, top: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryGreen,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(course, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),

                        // Section cards in a wrap (not row, to handle overflow)
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: sections.map<Widget>((s) {
                            final section = (s['section'] ?? 'Unknown').toString();
                            final year = (s['year'] ?? '').toString();
                            
                            return Container(
                              width: 200,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppConstants.lightGreen, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    year,
                                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 4),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Exit bar
              _exitBar(isListening),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── TABLE VIEW – single section schedule ────────────────────────────────────
class _ScheduleTableView extends StatelessWidget {
  final Map<String, dynamic>? scheduleData;
  const _ScheduleTableView({this.scheduleData, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final bool isListening = kioskState.isListening;

    if (scheduleData == null) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        body: const Center(child: Text('No schedule data', style: TextStyle(fontSize: 20))),
      );
    }

    final section = (scheduleData!['section'] ?? 'Unknown').toString();
    final year = (scheduleData!['year'] ?? '').toString();
    final building = (scheduleData!['building'] ?? '').toString();
    final subjects = scheduleData!['subjects'] as List? ?? [];

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_today, color: Colors.white, size: 35),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(section, style: AppConstants.headerStyle.copyWith(fontSize: 36)),
                        Text('$year  •  $building', style: AppConstants.subtitleStyle.copyWith(fontSize: 18)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Table
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppConstants.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      // Column headers
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Expanded(flex: 3, child: Text('Subject', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                            Expanded(flex: 2, child: Text('Day', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                            Expanded(flex: 2, child: Text('Time', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                            Expanded(flex: 1, child: Text('Room', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Rows
                      Expanded(
                        child: ListView.builder(
                          itemCount: subjects.length,
                          itemBuilder: (ctx, i) {
                            final sub = subjects[i] as Map<String, dynamic>;
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              decoration: BoxDecoration(
                                color: i % 2 == 0 ? AppConstants.backgroundColor : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppConstants.lightGreen.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(flex: 3, child: Text((sub['subject'] ?? '').toString(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
                                  Expanded(flex: 2, child: Text((sub['day'] ?? '').toString(), style: const TextStyle(fontSize: 16), textAlign: TextAlign.center)),
                                  Expanded(flex: 2, child: Text((sub['time'] ?? '').toString(), style: const TextStyle(fontSize: 16), textAlign: TextAlign.center)),
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppConstants.primaryGreen,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        (sub['room'] ?? '').toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              _exitBar(isListening),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared exit bar ─────────────────────────────────────────────────────────
Widget _exitBar(bool isListening) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
    decoration: BoxDecoration(
      color: isListening ? AppConstants.primaryGreen : AppConstants.lightGreen.withOpacity(0.2),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: AppConstants.primaryGreen, width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isListening ? Icons.mic : Icons.mic_none,
          color: isListening ? Colors.white : AppConstants.primaryGreen,
          size: 24,
        ),
        const SizedBox(width: 12),
        Text(
          isListening ? 'Listening... Say "exit" to go back' : 'Say "exit" to go back',
          style: TextStyle(
            color: isListening ? Colors.white : AppConstants.primaryGreen,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}