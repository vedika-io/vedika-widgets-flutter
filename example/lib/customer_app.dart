import 'package:flutter/material.dart';
import 'package:vedika_widgets/vedika_widgets.dart';

void main() => runApp(const ReadingsApp());

class ReadingsApp extends StatefulWidget {
  const ReadingsApp({super.key});
  @override
  State<ReadingsApp> createState() => _ReadingsAppState();
}

class _ReadingsAppState extends State<ReadingsApp> {
  // Your colours. Change this map and every widget recolours; nothing is fetched again.
  Map<String, dynamic> theme = {'seed': '#0d9488', 'mode': 'light', 'skin': 'minimal'};

  // The free sandbox: demo readings, no key.
  final provider = CustomerDataProvider();

  @override
  void dispose() {
    provider.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: VedikaRoles.fromTheme(theme).bg,
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            // Lets the person using your app pick an accent, and light or dark.
            CustomerThemePicker(
              theme: theme,
              onChanged: (next) => setState(() => theme = next),
            ),
            const SizedBox(height: 16),
            CustomerWidget(type: 'moon-phase', theme: theme, provider: provider),
            const SizedBox(height: 16),
            VedikaWidget(
              type: 'birth-chart',
              input: const {
                'datetime': '1990-05-15T10:30:00',
                'latitude': 19.076,
                'longitude': 72.8777,
                'timezone': '+05:30',
              },
              theme: theme,
              provider: provider,
            ),
          ]),
        ),
      ),
    );
  }
}
