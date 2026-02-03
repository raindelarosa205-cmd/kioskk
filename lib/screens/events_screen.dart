import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/kiosk_state.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({Key? key}) : super(key: key);

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'academic': return AppConstants.primaryGreen;
      case 'sports': return const Color(0xFF1565C0);
      case 'social': return const Color(0xFFE65100);
      case 'career': return const Color(0xFF6A1B9A);
      default: return AppConstants.primaryGreen;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'academic': return Icons.school;
      case 'sports': return Icons.sports;
      case 'social': return Icons.celebration;
      case 'career': return Icons.business_center;
      default: return Icons.event;
    }
  }

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final bool isListening = kioskState.isListening;
    final data = kioskState.currentData;
    final events = data?['events'] as List? ?? [];

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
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
                    child: const Icon(Icons.event, color: Colors.white, size: 35),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Campus Events', style: AppConstants.headerStyle.copyWith(fontSize: 36)),
                      const SizedBox(height: 5),
                      Text('Tamaraw Building', style: AppConstants.subtitleStyle.copyWith(fontSize: 18)),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Events List
              Expanded(
                child: ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final category = event['category'] ?? 'Other';
                    final catColor = _getCategoryColor(category);
                    final catIcon = _getCategoryIcon(category);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4)),
                        ],
                        border: Border(
                          left: BorderSide(color: catColor, width: 5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category icon
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: catColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(catIcon, color: catColor, size: 28),
                            ),

                            const SizedBox(width: 18),

                            // Event info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title + Category badge
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        event['title'] ?? '',
                                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: catColor.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          category,
                                          style: TextStyle(fontSize: 13, color: catColor, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Date & Time row
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today, size: 16, color: Colors.grey[500]),
                                      const SizedBox(width: 6),
                                      Text(event['date'] ?? '', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
                                      const SizedBox(width: 20),
                                      Icon(Icons.access_time, size: 16, color: Colors.grey[500]),
                                      const SizedBox(width: 6),
                                      Text(event['time'] ?? '', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  // Location
                                  Row(
                                    children: [
                                      Icon(Icons.place, size: 16, color: catColor),
                                      const SizedBox(width: 6),
                                      Text(event['location'] ?? '', style: TextStyle(fontSize: 15, color: catColor, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  // Description
                                  Text(
                                    event['description'] ?? '',
                                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Voice exit bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}