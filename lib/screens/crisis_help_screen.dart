import 'package:flutter/material.dart';
import '../services/hotline_config_service.dart';

class CrisisHelpScreen extends StatefulWidget {
  const CrisisHelpScreen({super.key});

  @override
  State<CrisisHelpScreen> createState() => _CrisisHelpScreenState();
}

class _CrisisHelpScreenState extends State<CrisisHelpScreen> {
  String _selectedRegion = 'Rwanda';

  @override
  Widget build(BuildContext context) {
    final filteredHotlines = HotlineConfigService.hotlines
        .where((h) => h.region == _selectedRegion || h.region == 'International')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency & Crisis Support'),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.favorite, color: Colors.red.shade700, size: 36),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your life matters.',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'If you are in immediate danger or feeling hopeless, please reach out to these free, 24/7 confidential services right now.',
                            style: TextStyle(fontSize: 13, color: Colors.red.shade900),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Region:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  DropdownButton<String>(
                    value: _selectedRegion,
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedRegion = val);
                    },
                    items: const [
                      DropdownMenuItem(value: 'Rwanda', child: Text('Rwanda (🇷🇼)')),
                      DropdownMenuItem(value: 'Africa', child: Text('Africa (Pan-African)')),
                      DropdownMenuItem(value: 'United States', child: Text('United States')),
                      DropdownMenuItem(value: 'Canada', child: Text('Canada')),
                      DropdownMenuItem(value: 'United Kingdom', child: Text('United Kingdom')),
                      DropdownMenuItem(value: 'International', child: Text('International')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...filteredHotlines.map((hotline) => _buildHotlineCard(hotline)),
              const SizedBox(height: 24),
              const Text(
                'Immediate Grounding & Breathing',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '5-4-3-2-1 Grounding Technique:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    SizedBox(height: 8),
                    Text('• 5 things you can see around you right now'),
                    Text('• 4 things you can physically touch'),
                    Text('• 3 things you can hear'),
                    Text('• 2 things you can smell'),
                    Text('• 1 thing you can taste'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHotlineCard(HotlineInfo hotline) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hotline.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              hotline.description,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (hotline.callNumber.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.phone, size: 16),
                    label: Text('Call ${hotline.callNumber}'),
                    onPressed: () => HotlineConfigService.makeCall(hotline.callNumber),
                  ),
                if (hotline.smsNumber.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.message, size: 16),
                    label: Text('Text ${hotline.smsNumber}'),
                    onPressed: () => HotlineConfigService.sendSms(
                      hotline.smsNumber,
                      hotline.smsBody,
                    ),
                  ),
                if (hotline.webUrl.isNotEmpty)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.language, size: 16),
                    label: const Text('Website'),
                    onPressed: () => HotlineConfigService.openWeb(hotline.webUrl),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
