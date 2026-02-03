import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/kiosk_state.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final kioskState = Provider.of<KioskState>(context);
    final bool isListening = kioskState.isListening;
    final data = kioskState.currentData;

    // Determine what to show based on data
    String? topic = data?['topic'];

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
                    child: const Icon(Icons.info, color: Colors.white, size: 35),
                  ),
                  const SizedBox(width: 20),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('About OLFU', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                        Text('School Information', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Content based on topic
              Expanded(
                child: topic == null 
                    ? _buildMainMenu(context)
                    : _buildTopicContent(topic, data!),
              ),

              const SizedBox(height: 16),

              // Exit bar
              _buildExitBar(isListening),
            ],
          ),
        ),
      ),
    );
  }

  // Main menu - shows all available topics
  Widget _buildMainMenu(BuildContext context) {
    final topics = [
      {
        'icon': Icons.person,
        'title': 'Dean of Administrator',
        'subtitle': 'Say: "dean of administrator"',
        'color': const Color(0xFF1976D2),
      },
      {
        'icon': Icons.school,
        'title': 'Dean of BSIT and BSCS',
        'subtitle': 'Say: "dean of BSIT"',
        'color': const Color(0xFF388E3C),
      },
      {
        'icon': Icons.visibility,
        'title': 'Vision & Mission',
        'subtitle': 'Say: "vision mission"',
        'color': const Color(0xFFF57C00),
      },
      {
        'icon': Icons.favorite,
        'title': 'Core Values',
        'subtitle': 'Say: "core values"',
        'color': const Color(0xFFD32F2F),
      },
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What would you like to know?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.3,
              ),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: (topic['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: topic['color'] as Color, width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(topic['icon'] as IconData, size: 50, color: topic['color'] as Color),
                      const SizedBox(height: 12),
                      Text(
                        topic['title'] as String,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: topic['color'] as Color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        topic['subtitle'] as String,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Topic content display
  Widget _buildTopicContent(String topic, Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Topic header
            Row(
              children: [
                Icon(_getIconForTopic(topic), size: 40, color: AppConstants.primaryGreen),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _getTitleForTopic(topic),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(thickness: 2, color: Color(0xFF66BB6A)),
            const SizedBox(height: 24),

            // Content
            ..._buildContentForTopic(topic, data),
          ],
        ),
      ),
    );
  }

  IconData _getIconForTopic(String topic) {
    switch (topic) {
      case 'dean_admin': return Icons.person;
      case 'dean_bsit': return Icons.school;
      case 'vision_mission': return Icons.visibility;
      case 'core_values': return Icons.favorite;
      default: return Icons.info;
    }
  }

  String _getTitleForTopic(String topic) {
    switch (topic) {
      case 'dean_admin': return 'Dean of Administrator';
      case 'dean_bsit': return 'Dean of BSIT and BSCS';
      case 'vision_mission': return 'Vision & Mission of OLFU';
      case 'core_values': return 'Core Values';
      default: return 'Information';
    }
  }

  List<Widget> _buildContentForTopic(String topic, Map<String, dynamic> data) {
    switch (topic) {
      case 'dean_admin':
        return [
          _buildInfoCard(
            'Name',
            data['dean_admin_name'] ?? 'Dr. Juan Dela Cruz',
            Icons.badge,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Position',
            'Dean of Administrator',
            Icons.work,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Department',
            'Office of the Administrator',
            Icons.business,
          ),
        ];

      case 'dean_bsit':
        return [
          _buildInfoCard(
            'Name',
            data['dean_bsit_name'] ?? 'Dr. Maria Santos',
            Icons.badge,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Position',
            'Dean of BSIT and BSCS',
            Icons.work,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Programs',
            'Bachelor of Science in Information Technology\nBachelor of Science in Computer Science',
            Icons.computer,
          ),
        ];

      case 'vision_mission':
        return [
          _buildSectionHeader('Vision'),
          const SizedBox(height: 12),
          _buildTextBlock(data['vision'] ?? 
            'To be a leading educational institution that provides quality education and produces globally competitive graduates.'),
          const SizedBox(height: 24),
          _buildSectionHeader('Mission'),
          const SizedBox(height: 12),
          _buildTextBlock(data['mission'] ?? 
            'To provide accessible, affordable, and quality education that develops students into competent professionals with strong moral values.'),
        ];

      case 'core_values':
        final values = (data['core_values'] as List?)?.cast<String>() ?? [
          'Excellence',
          'Integrity',
          'Service',
          'Innovation',
          'Compassion',
        ];
        return [
          ...values.map((value) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildValueItem(value),
          )).toList(),
        ];

      default:
        return [const Text('No information available')];
    }
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8F4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF66BB6A), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppConstants.primaryGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppConstants.primaryGreen,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E7D32),
          ),
        ),
      ],
    );
  }

  Widget _buildTextBlock(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          height: 1.6,
          color: Color(0xFF424242),
        ),
      ),
    );
  }

  Widget _buildValueItem(String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppConstants.lightGreen, width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 28),
          const SizedBox(width: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExitBar(bool isListening) {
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
}