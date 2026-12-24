/// glyphs.dart — Vedika Widget SDK · astrological glyph set (the same map in every kit).
///
/// Unicode astrological glyphs are the visual shorthand the whole domain runs on —
/// the cheapest, highest-recognition aesthetic upgrade. Pure strings, so every
/// platform (web/Dart/Swift/Kotlin/TS) uses the SAME map with zero asset pipeline.
library;

const Map<String, String> signGlyphs = {
  'aries': '♈', 'taurus': '♉', 'gemini': '♊', 'cancer': '♋', 'leo': '♌', 'virgo': '♍',
  'libra': '♎', 'scorpio': '♏', 'sagittarius': '♐', 'capricorn': '♑', 'aquarius': '♒', 'pisces': '♓',
};

const Map<String, String> planetGlyphs = {
  'sun': '☉', 'moon': '☽', 'mercury': '☿', 'venus': '♀', 'mars': '♂', 'jupiter': '♃', 'saturn': '♄',
  'rahu': '☊', 'ketu': '☋', 'uranus': '♅', 'neptune': '♆', 'pluto': '♇', 'ascendant': '↑', 'lagna': '↑',
};

// timing/quality marks (auspicious vs not) — used on choghadiya / muhurta bands
const Map<String, String> qualityGlyphs = {
  'excellent': '✦', 'good': '◆', 'auspicious': '✦', 'neutral': '◦', 'average': '◦', 'bad': '✕', 'inauspicious': '✕',
};

String _norm(Object? s) => (s ?? '').toString().trim().toLowerCase();

String signGlyph(Object? name) => signGlyphs[_norm(name)] ?? '';
String planetGlyph(Object? name) => planetGlyphs[_norm(name)] ?? '';
String qualityGlyph(Object? name) => qualityGlyphs[_norm(name)] ?? '';
