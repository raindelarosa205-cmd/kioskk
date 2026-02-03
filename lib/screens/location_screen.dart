import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/kiosk_state.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final bool isListening = kioskState.isListening;
    final data = kioskState.currentData;
    
    // Extract the classroom from voice command (e.g., "CL3", "classroom 3")
    final String targetRoom = (data?['classroom'] ?? '').toString().toUpperCase();

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header
              Text(
                'CLASSROOM LOCATION',
                style: AppConstants.headerStyle.copyWith(fontSize: 36),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Tamaraw Building',
                style: AppConstants.subtitleStyle,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              // Listening indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: isListening ? AppConstants.primaryGreen : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isListening ? 'Listening...' : 'Voice off',
                    style: TextStyle(
                      color: isListening ? AppConstants.primaryGreen : Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Show what user asked for
              if (targetRoom.isNotEmpty)
                Text(
                  '"Where\'s $targetRoom?"',
                  style: AppConstants.titleStyle.copyWith(fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 24),

              // 2D Building Map
              Expanded(
                child: BuildingFloorPlan(targetRoom: targetRoom),
              ),

              const SizedBox(height: 20),

              // Back button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppConstants.primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isListening ? 'Say "back" to return' : 'Say "back" to return',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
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

class BuildingFloorPlan extends StatelessWidget {
  final String targetRoom;

  const BuildingFloorPlan({Key? key, required this.targetRoom}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppConstants.primaryGreen.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CustomPaint(
          painter: FloorPlanPainter(targetRoom: targetRoom),
          child: Container(),
        ),
      ),
    );
  }
}

class FloorPlanPainter extends CustomPainter {
  final String targetRoom;

  FloorPlanPainter({required this.targetRoom});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.black26;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    // Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFF5F5F5),
    );

    // Define classroom positions (top row)
    final double roomWidth = size.width / 7;
    final double roomHeight = size.height * 0.25;
    final double topMargin = size.height * 0.15;

    final List<Map<String, dynamic>> rooms = [
      {'name': 'CL6', 'x': 0, 'color': const Color(0xFFE0E0E0)},
      {'name': 'CL5', 'x': roomWidth, 'color': const Color(0xFFE0E0E0)},
      {'name': 'CL4', 'x': roomWidth * 2, 'color': const Color(0xFFE0E0E0)},
      {'name': 'MAC LAB', 'x': roomWidth * 3, 'color': const Color(0xFFD0D0D0)},
      {'name': 'CL2', 'x': roomWidth * 4, 'color': const Color(0xFFE0E0E0)},
      {'name': 'CL1', 'x': roomWidth * 5, 'color': const Color(0xFFE0E0E0)},
    ];

    // Draw classrooms
    for (var room in rooms) {
      final isHighlighted = room['name'].toString().replaceAll(' ', '').toUpperCase() == 
                             targetRoom.replaceAll(' ', '').toUpperCase();
      
      final rect = Rect.fromLTWH(
        room['x'] as double,
        topMargin,
        roomWidth * 0.95,
        roomHeight,
      );

      // Highlight effect
      if (isHighlighted) {
        paint.color = AppConstants.primaryGreen;
        canvas.drawRect(rect, paint);
        
        // Glow effect
        paint.color = AppConstants.primaryGreen.withOpacity(0.3);
        canvas.drawRect(
          rect.inflate(8),
          paint,
        );
      } else {
        paint.color = room['color'] as Color;
        canvas.drawRect(rect, paint);
      }

      // Border
      canvas.drawRect(rect, borderPaint);

      // Room label
      textPainter.text = TextSpan(
        text: room['name'] as String,
        style: TextStyle(
          color: isHighlighted ? Colors.white : Colors.black87,
          fontSize: 16,
          fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (room['x'] as double) + (roomWidth * 0.95 - textPainter.width) / 2,
          topMargin + (roomHeight - textPainter.height) / 2,
        ),
      );
    }

    // Draw Entrance (right side)
    final entranceRect = Rect.fromLTWH(
      roomWidth * 6,
      topMargin,
      roomWidth * 0.95,
      roomHeight,
    );
    paint.color = const Color(0xFFFFE0CC);
    canvas.drawRect(entranceRect, paint);
    canvas.drawRect(entranceRect, borderPaint);

    textPainter.text = const TextSpan(
      text: 'Entrance',
      style: TextStyle(
        color: Colors.black87,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        roomWidth * 6 + (roomWidth * 0.95 - textPainter.width) / 2,
        topMargin + (roomHeight - textPainter.height) / 2,
      ),
    );

    // Draw hallway/corridor
    final corridorY = topMargin + roomHeight + 20;
    final corridorRect = Rect.fromLTWH(0, corridorY, size.width, 40);
    paint.color = const Color(0xFFCCCCCC);
    canvas.drawRect(corridorRect, paint);

    // Draw direction arrows in hallway
    _drawArrow(canvas, Size(size.width, 40), Offset(size.width * 0.3, corridorY + 20), true);
    _drawArrow(canvas, Size(size.width, 40), Offset(size.width * 0.7, corridorY + 20), false);

    // Draw Parking Lot (bottom left, larger)
    final parkingY = corridorY + 60;
    final parkingRect = Rect.fromLTWH(
      0,
      parkingY,
      size.width * 0.7,
      size.height - parkingY - 20,
    );
    paint.color = const Color(0xFFD4C4B0);
    canvas.drawRect(parkingRect, paint);
    canvas.drawRect(parkingRect, borderPaint);

    textPainter.text = const TextSpan(
      text: 'Parking Lot',
      style: TextStyle(
        color: Colors.black87,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (parkingRect.width - textPainter.width) / 2,
        parkingY + (parkingRect.height - textPainter.height) / 2,
      ),
    );

    // Draw Elevator (bottom right)
    final elevatorRect = Rect.fromLTWH(
      size.width * 0.72,
      parkingY,
      size.width * 0.26,
      size.height - parkingY - 20,
    );
    paint.color = const Color(0xFFBBBBBB);
    canvas.drawRect(elevatorRect, paint);
    canvas.drawRect(elevatorRect, borderPaint);

    textPainter.text = const TextSpan(
      text: 'Elevator',
      style: TextStyle(
        color: Colors.black87,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        size.width * 0.72 + (size.width * 0.26 - textPainter.width) / 2,
        parkingY + (elevatorRect.height - textPainter.height) / 2,
      ),
    );

    // Draw "Ground Floor" label
    textPainter.text = const TextSpan(
      text: 'Ground Floor',
      style: TextStyle(
        color: Colors.black54,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - textPainter.width - 20, 20));
  }

  void _drawArrow(Canvas canvas, Size size, Offset center, bool pointUp) {
    final paint = Paint()
      ..color = Colors.black45
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (pointUp) {
      path.moveTo(center.dx - 8, center.dy + 5);
      path.lineTo(center.dx, center.dy - 5);
      path.lineTo(center.dx + 8, center.dy + 5);
    } else {
      path.moveTo(center.dx - 8, center.dy);
      path.lineTo(center.dx, center.dy);
      path.moveTo(center.dx, center.dy);
      path.lineTo(center.dx + 8, center.dy);
      path.moveTo(center.dx + 3, center.dy - 5);
      path.lineTo(center.dx + 8, center.dy);
      path.lineTo(center.dx + 3, center.dy + 5);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(FloorPlanPainter oldDelegate) => targetRoom != oldDelegate.targetRoom;
}