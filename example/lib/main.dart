// Vedika Widgets — Flutter example gallery.
//
// The VedikaThemePicker sits on
// top, and a scroll of VedikaWidget instances below recolor live when the picker
// changes. Same view-models + the same theme map the web/native SDKs render.
//
// Run: cd example && flutter run   (uses the keyless sandbox: nine readings a run, ten calls a minute)
import 'package:flutter/material.dart';
import 'package:vedika_widgets/vedika_widgets.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});
  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  // The single source of theme truth — the picker reports here, the widgets read it.
  Map<String, dynamic> _theme = {'seed': '#d97706', 'mode': 'light', 'skin': 'gond'};

  @override
  Widget build(BuildContext context) {
    final dark = _theme['mode'] == 'dark';
    return MaterialApp(
      title: 'Vedika Widgets',
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: Scaffold(
        appBar: AppBar(title: const Text('Vedika Widgets — Flutter')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text(
            'Pick a color, mode, or skin — the widgets recolor live and stay legible (WCAG-guarded).',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 14),
          // Picker on top, wired to setState.
          VedikaThemePicker(
            theme: _theme,
            onChanged: (t) => setState(() => _theme = t),
          ),
          const SizedBox(height: 16),
          // A scroll of widgets below, each fed the live theme map. POST widgets take
          // their request body through `input` (see widgets[type].inputExample). Birth
          // details need a timezone unless the datetime carries its own offset.
          // Panchang, choghadiya and rahu-kaal given coordinates without a datetime
          // send the current instant (at the input's '+HH:MM' timezone when it has one).
          VedikaWidget(type: 'daily-horoscope', params: const {'sign': 'aries'}, theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(type: 'panchang', theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(type: 'choghadiya', theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(type: 'rahu-kaal', theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(type: 'moon-phase', theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(type: 'numerology', input: const {'birthDate': '1990-05-15'}, theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(type: 'tarot-draw', input: const {'question': 'What should I focus on this week?'}, theme: _theme),
          const SizedBox(height: 16),
          VedikaWidget(
            type: 'birth-chart',
            input: const {'datetime': '1990-05-15T10:30:00', 'latitude': 19.076, 'longitude': 72.8777, 'timezone': '+05:30'},
            theme: _theme,
          ),
          const SizedBox(height: 16),
          VedikaWidget(
            type: 'compatibility',
            input: const {
              'male': {'datetime': '1990-05-15T10:30:00', 'latitude': 19.076, 'longitude': 72.8777, 'timezone': '+05:30'},
              'female': {'datetime': '1992-08-20T06:15:00', 'latitude': 28.6139, 'longitude': 77.209, 'timezone': '+05:30'},
            },
            theme: _theme,
          ),
        ]),
      ),
    );
  }
}
