/// view_models.dart — Dart port of the kits' shared JavaScript core ("core" below).
///
/// Same primitives (card·list·grid·score·cards·chart·timing·glance), same widget
/// registry, same adapters (raw API `data` -> view-model). Pure Dart (no Flutter) so
/// it runs under `dart test`. The Flutter UI layer renders these exact view-models.
///
/// Parity rule: every adapter produces exactly what core produces for the same input.
/// Where core relies on JavaScript semantics (truthiness, `String()`, `Number()`,
/// `parseFloat`, `Math.round`) this file uses the small helpers below so the values
/// match. `toJson()` on each view-model emits core's JSON shape: a field core leaves
/// `undefined` is an absent key.
library;

// ---- view-models ------------------------------------------------------------

class LabelValue {
  final String label;
  final String value;
  final String? hint;
  const LabelValue(this.label, this.value, {this.hint});

  Map<String, Object?> toJson() => {'label': label, 'value': value, if (hint != null) 'hint': hint};
}

class Section {
  final String label;
  final String text;
  const Section(this.label, this.text);

  Map<String, Object?> toJson() => {'label': label, 'text': text};
}

/// One view-model class per primitive (only the fields each primitive renders).
class CardVM {
  final String title;
  final String? subtitle;
  final List<LabelValue> badges;
  final String? body;
  final List<Section> sections;
  const CardVM({required this.title, this.subtitle, this.badges = const [], this.body, this.sections = const []});

  Map<String, Object?> toJson() => {
        'title': title,
        if (subtitle != null) 'subtitle': subtitle,
        'badges': [for (final b in badges) b.toJson()],
        if (body != null) 'body': body,
        'sections': [for (final s in sections) s.toJson()],
      };
}

/// list and grid share this shape ({title, subtitle?, items}).
class ListVM {
  final String title;
  final String? subtitle;
  final List<LabelValue> items;
  const ListVM({required this.title, this.subtitle, this.items = const []});

  Map<String, Object?> toJson() => {
        'title': title,
        if (subtitle != null) 'subtitle': subtitle,
        'items': [for (final i in items) i.toJson()],
      };
}

class TimingBand {
  final String label;
  final String range;
  final String? quality;
  final bool active;
  const TimingBand(this.label, this.range, {this.quality, this.active = false});

  Map<String, Object?> toJson() => {'label': label, 'range': range, if (quality != null) 'quality': quality, 'active': active};
}

class TimingVM {
  final String title;
  final String? subtitle;
  final List<TimingBand> bands;
  const TimingVM({required this.title, this.subtitle, this.bands = const []});

  Map<String, Object?> toJson() => {
        'title': title,
        if (subtitle != null) 'subtitle': subtitle,
        'bands': [for (final b in bands) b.toJson()],
      };
}

class TarotCard {
  final String? position;
  final String name;
  final bool reversed;
  final String? meaning;
  const TarotCard(this.name, {this.position, this.reversed = false, this.meaning});

  Map<String, Object?> toJson() => {
        if (position != null) 'position': position,
        'name': name,
        'reversed': reversed,
        if (meaning != null) 'meaning': meaning,
      };
}

class CardsVM {
  final String title;
  final List<TarotCard> cards;
  const CardsVM({required this.title, this.cards = const []});

  Map<String, Object?> toJson() => {'title': title, 'cards': [for (final c in cards) c.toJson()]};
}

/// One factor row in a score (e.g. a Guna-Milan koota): {label, score 0..100}.
class ScoreFactor {
  final String label;
  final double score;
  const ScoreFactor(this.label, this.score);

  Map<String, Object?> toJson() => {'label': label, 'score': score};
}

/// score = the compatibility/strength primitive: a 0..100 score (rendered as a ring),
/// an optional verdict label, and optional factor bars. Mirrors the core score schema
/// {title, score, label?, factors?:[{label,score}]}; core omits `factors` when there
/// are none, so an empty [factors] list is an absent key in [toJson].
class ScoreVM {
  final String title;
  final double score;
  final String? label;
  final List<ScoreFactor> factors;
  const ScoreVM({required this.title, required this.score, this.label, this.factors = const []});

  Map<String, Object?> toJson() => {
        'title': title,
        'score': score,
        if (label != null) 'label': label,
        if (factors.isNotEmpty) 'factors': [for (final f in factors) f.toJson()],
      };
}

class Planet {
  final String name;
  final String sign;
  final double? degree;
  final int? house;
  const Planet(this.name, this.sign, {this.degree, this.house});

  Map<String, Object?> toJson() => {
        'name': name,
        'sign': sign,
        if (degree != null) 'degree': degree,
        if (house != null) 'house': house,
      };
}

/// [subtitle] carries production's precision note when a chart was cast with a
/// degraded birth time (e.g. a date without a time is cast for 12:00 local).
class ChartVM {
  final String title;
  final String? subtitle;
  final String? ascendant;
  final List<Planet> planets;
  const ChartVM({required this.title, this.subtitle, this.ascendant, this.planets = const []});

  Map<String, Object?> toJson() => {
        'title': title,
        if (subtitle != null) 'subtitle': subtitle,
        if (ascendant != null) 'ascendant': ascendant,
        'planets': [for (final p in planets) p.toJson()],
      };
}

/// glance = the watch/complication primitive: ONE datum, big, glanceable,
/// optional tone (good|bad|neutral) + stale marker. Mirrors the core glance schema.
/// Core adapters never set `stale`, so `false` is an absent key in [toJson].
class GlanceVM {
  final String title;
  final String? glyph;
  final String value;
  final String? sub;
  final String? footnote;
  final String? tone; // 'good' | 'bad' | 'neutral'
  final bool stale;
  const GlanceVM({required this.title, this.glyph, required this.value, this.sub, this.footnote, this.tone, this.stale = false});

  Map<String, Object?> toJson() => {
        'title': title,
        if (glyph != null) 'glyph': glyph,
        'value': value,
        if (sub != null) 'sub': sub,
        if (footnote != null) 'footnote': footnote,
        if (tone != null) 'tone': tone,
        if (stale) 'stale': true,
      };
}

// ---- registry types ---------------------------------------------------------

class Endpoint {
  final String method;
  final String sandboxPath;
  final String prodPath;
  const Endpoint(this.method, this.sandboxPath, this.prodPath);
}

/// A widget = primitive + endpoint + adapter. status: 'ready' (adapter verified) | 'contract'.
///
/// [requiredInput] lists the request fields the widget needs (JSON body for POST
/// widgets, query parameters for GET widgets). Each entry is a key (`String`) or a
/// list of alternative keys (`List<String>`); see [missingInput].
/// [requiredBirth] lists keys of nested birth-detail maps ('' is the input itself):
/// each needs a datetime, latitude and longitude, and a timezone unless the datetime
/// carries its own offset (see [birthKeys] for the accepted aliases).
/// [anchorNow] marks widgets that answer for "now"; see [requestInput].
/// [inputExample] is a request input that satisfies both.
class WidgetSpec {
  final String title;
  final String primitive;
  final Endpoint endpoint;
  final String status;
  final List<String> pathParams;
  final List<Object> requiredInput;
  final List<String> requiredBirth;
  final bool anchorNow;
  final Map<String, dynamic>? inputExample;
  final Object Function(Map<String, dynamic> raw)? adapt;
  const WidgetSpec({
    required this.title,
    required this.primitive,
    required this.endpoint,
    this.status = 'contract',
    this.pathParams = const [],
    this.requiredInput = const [],
    this.requiredBirth = const [],
    this.anchorNow = false,
    this.inputExample,
    this.adapt,
  });
}

/// core's `asObject()`: a map, else an empty one (a list or scalar has no fields).
Map<dynamic, dynamic> _asObject(Object? v) => v is Map ? v : const <String, dynamic>{};

/// core's `present()`: the key is set to something other than null or ''.
bool _present(Map<dynamic, dynamic> obj, String k) {
  final v = obj[k];
  return v != null && v != '';
}

/// Birth details and the other names the API accepts for them.
const Map<String, List<String>> birthKeys = {
  'datetime': ['datetime', 'dateTime', 'date', 'dateOfBirth', 'date_of_birth', 'dob', 'birth_date', 'birthDate'],
  'latitude': ['latitude', 'lat'],
  'longitude': ['longitude', 'lon', 'lng', 'long'],
  'timezone': ['timezone', 'tz'],
};

final RegExp _hasOffset = RegExp(r'[T ]\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(?:Z|[+-]\d{2}:?\d{2})$', caseSensitive: false);

/// The birth fields still missing from [obj]. Production reads a datetime with no
/// offset and no timezone as UTC, so the timezone is required unless the datetime
/// carries one.
List<String> _birthGaps(Map<dynamic, dynamic> obj) {
  final gaps = [
    for (final f in const ['datetime', 'latitude', 'longitude'])
      if (!birthKeys[f]!.any((k) => _present(obj, k))) f,
  ];
  Object? when;
  for (final k in birthKeys['datetime']!) {
    if (_present(obj, k)) {
      when = obj[k];
      break;
    }
  }
  final hasZone = birthKeys['timezone']!.any((k) => _present(obj, k));
  if (!hasZone && !(when != null && _hasOffset.hasMatch(_jsString(when)))) gaps.add('timezone');
  return gaps;
}

/// Required request input the caller has not supplied (empty = ready to fetch).
///
/// A key is present unless it is missing, null or an empty string. A [WidgetSpec.requiredInput]
/// entry that is a list of alternatives is satisfied by any one of them and is reported
/// as the keys joined with ' or '. Then, for each [WidgetSpec.requiredBirth] key: the key
/// itself when it is absent, else its missing birth fields ('datetime', 'latitude',
/// 'longitude', 'timezone'), prefixed 'key.' unless the key is '' (the input itself).
List<String> missingInput(WidgetSpec? spec, Map<String, dynamic>? input) {
  final have = _asObject(input);
  final out = <String>[];
  for (final entry in spec?.requiredInput ?? const <Object>[]) {
    if (entry is List) {
      if (!entry.any((k) => _present(have, '$k'))) out.add(entry.map((e) => '$e').join(' or '));
    } else if (!_present(have, '$entry')) {
      out.add('$entry');
    }
  }
  for (final at in spec?.requiredBirth ?? const <String>[]) {
    if (at != '' && !_present(have, at)) {
      out.add(at);
      continue;
    }
    for (final f in _birthGaps(at == '' ? have : _asObject(have[at]))) {
      out.add(at == '' ? f : '$at.$f');
    }
  }
  return out;
}

final RegExp _zoneOnly = RegExp(r'^[+-]\d{2}:?\d{2}$');

/// The input a widget actually sends. Widgets with [WidgetSpec.anchorNow] (panchang,
/// choghadiya, rahu-kaal) answer for "now"; given coordinates without a datetime,
/// production stamps the UTC clock with the local offset, which is hours off. The
/// widget sends the current instant instead, at the input's '±HH:MM' timezone when it
/// has one ('YYYY-MM-DDTHH:MM:SS+HH:MM'), else in UTC ('YYYY-MM-DDTHH:MM:SSZ').
///
/// [nowMs] is the current time in epoch milliseconds (default: the device clock).
/// The input is returned unchanged (the same map) when nothing is added.
Map<String, dynamic> requestInput(WidgetSpec? spec, Map<String, dynamic>? input, [int? nowMs]) {
  final have = input ?? <String, dynamic>{};
  if (spec == null || !spec.anchorNow) return have;
  bool has(String f) => birthKeys[f]!.any((k) => _present(have, k)) || (f == 'datetime' && _present(have, 'time'));
  if (has('datetime') || !(has('latitude') || has('longitude'))) return have;
  String? tz;
  for (final k in birthKeys['timezone']!) {
    final v = have[k];
    if (v is String && _zoneOnly.hasMatch(v)) {
      tz = v;
      break;
    }
  }
  final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
  String wall(int ms) {
    final t = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    return '${t.year.toString().padLeft(4, '0')}-${_pad2(t.month)}-${_pad2(t.day)}T${_pad2(t.hour)}:${_pad2(t.minute)}:${_pad2(t.second)}';
  }

  var datetime = '${wall(now)}Z';
  if (tz != null) {
    final off = _offsetMinutes(tz)!;
    final abs = off.abs();
    datetime = '${wall(now + off * 60000)}${off < 0 ? '-' : '+'}${_pad2(abs ~/ 60)}:${_pad2(abs % 60)}';
  }
  return {...have, 'datetime': datetime};
}

const List<String> _signs = ['aries', 'taurus', 'gemini', 'cancer', 'leo', 'virgo', 'libra', 'scorpio', 'sagittarius', 'capricorn', 'aquarius', 'pisces'];

/// A path parameter value, as the web element resolves `{key}`: trimmed and
/// lower-cased, `sign` must be one of
/// the twelve signs, and anything missing or invalid is 'aries'. Not yet
/// percent-encoded.
String pathParam(String key, String? value) {
  final s = (value ?? '').trim().toLowerCase();
  if (key == 'sign') return _signs.contains(s) ? s : 'aries';
  return s.isEmpty ? 'aries' : s;
}

/// Fills an endpoint path's `{key}` placeholders from [params] with [pathParam],
/// percent-encoded.
String resolvePath(String path, Map<String, String?> params) =>
    path.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) => Uri.encodeComponent(pathParam(m.group(1)!, params[m.group(1)])));

// ---- JavaScript-semantics helpers ---------------------------------------------

/// JS truthiness: null, false, 0, NaN and '' are falsy; every Map/List is truthy.
bool _truthy(Object? v) {
  if (v == null) return false;
  if (v is bool) return v;
  if (v is num) return v != 0 && !v.isNaN;
  if (v is String) return v.isNotEmpty;
  return true;
}

/// JS `a || b`.
Object? _or(Object? a, Object? b) => _truthy(a) ? a : b;

/// JS `a && b` (b is evaluated eagerly; every use here is side-effect free).
Object? _and(Object? a, Object? b) => _truthy(a) ? b : a;

/// JS property read: `v.k` on a plain object; anything else has no such property.
Object? _get(Object? v, String k) => v is Map ? v[k] : null;

/// JS `typeof v === 'object' && v !== null` (arrays included).
bool _isObject(Object? v) => v is Map || v is List;

/// JS `String(v)`.
String _jsString(Object? v) {
  if (v == null) return 'null';
  if (v is String) return v;
  // JSON integers beyond 2^53 are doubles in JavaScript and print as such.
  if (v is int && (v > 9007199254740992 || v < -9007199254740992)) return _jsString(v.toDouble());
  if (v is double) {
    if (v.isNaN) return 'NaN';
    if (v.isInfinite) return v > 0 ? 'Infinity' : '-Infinity';
    if (v == 0) return '0'; // -0 too
    // Dart prints the same shortest round-trip digits as JavaScript, plus '.0' on
    // integral values (1.2345678901234567e19 -> '12345678901234567000.0').
    final s = v.toString();
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
  if (v is List) return v.map((e) => e == null ? '' : _jsString(e)).join(',');
  if (v is Map) return '[object Object]';
  return v.toString();
}

/// core's `str()`: undefined for null/'' else `String(v)`.
String? _str(Object? v) => (v == null || v == '') ? null : _jsString(v);

/// core's `cap()`: '' for a falsy value, else the first UTF-16 unit upper-cased.
///
/// Known deviation: this uses the Dart runtime's uppercase mapping, which has no
/// special casing ('ß' stays 'ß'; JavaScript gives 'SS') and may follow an older
/// Unicode version than the browser. API signs, periods and keys are ASCII.
String _cap(Object? s) {
  if (!_truthy(s)) return '';
  final t = _jsString(s);
  return t.isEmpty ? '' : t[0].toUpperCase() + t.substring(1);
}

/// core's `nameOf()`: `v.name` for an object, else v itself.
Object? _nameOf(Object? v) => _isObject(v) ? _get(v, 'name') : v;

/// JavaScript's whitespace and line terminators. Dart's `trim()` also strips U+0085,
/// which `Number()` and `parseFloat` do not.
final RegExp _jsLeadingSpace = RegExp('^[\t\n\v\f\r \u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF]+');
final RegExp _jsTrailingSpace = RegExp('[\t\n\v\f\r \u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF]+\$');
String _jsTrimLeft(String s) => s.replaceFirst(_jsLeadingSpace, '');
String _jsTrim(String s) => _jsTrimLeft(s).replaceFirst(_jsTrailingSpace, '');

final RegExp _jsNumeric = RegExp(r'^[+-]?(?:Infinity|(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)$');
final RegExp _jsFloatPrefix = RegExp(r'^[+-]?(?:Infinity|(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)');

double _parseJsDecimal(String s) {
  if (s.endsWith('Infinity')) return s.startsWith('-') ? double.negativeInfinity : double.infinity;
  return double.parse(s);
}

/// JS `Number(v)` for a present value (a missing key is NaN; see [_numberAt]).
double _jsNumber(Object? v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  if (v is bool) return v ? 1 : 0;
  if (v is List) return _jsNumber(_jsString(v));
  if (v is String) {
    final s = _jsTrim(v);
    if (s.isEmpty) return 0;
    if (_jsNumeric.hasMatch(s)) return _parseJsDecimal(s);
    final radix = RegExp(r'^0([xXoObB])([0-9a-fA-F]+)$').firstMatch(s);
    if (radix != null) {
      final base = {'x': 16, 'o': 8, 'b': 2}[radix.group(1)!.toLowerCase()]!;
      final n = int.tryParse(radix.group(2)!, radix: base);
      return n == null ? double.nan : n.toDouble();
    }
    return double.nan;
  }
  return double.nan;
}

/// JS `Number(m.key)`: undefined (missing key or non-object m) is NaN, null is 0.
double _numberAt(Object? m, String key) {
  if (m is! Map || !m.containsKey(key)) return double.nan;
  return _jsNumber(m[key]);
}

/// JS `Number(m.a ?? m.b)`.
double _numberEither(Object? m, String a, String b) {
  final av = _get(m, a);
  if (av != null) return _jsNumber(av);
  return _numberAt(m, b);
}

/// JS `parseFloat(s)`: the longest leading decimal literal, else NaN.
double _parseFloat(String s) {
  final m = _jsFloatPrefix.firstMatch(_jsTrimLeft(s));
  return m == null ? double.nan : _parseJsDecimal(m.group(0)!);
}

/// JS `Math.round` (halves round up, toward +infinity).
double _jsRound(double x) {
  if (!x.isFinite) return x;
  final f = x.floorToDouble();
  return (x - f >= 0.5) ? f + 1 : f;
}

/// A JS number as `${n}` would print it.
String _numText(double n) => _jsString(n);

// ---- time helpers (on-device + tests) ---------------------------------------

String _pad2(int n) => n.toString().padLeft(2, '0');
String _hhmm(DateTime t) => '${_pad2(t.hour)}:${_pad2(t.minute)}';
String _deviceHHMM(DateTime t) => _hhmm(t.toLocal());

/// core's `offsetMinutes()`: the UTC offset, in minutes, that a whole '±HH[:]MM'
/// string or an ISO date-time ending in one carries.
final RegExp _offsetTail = RegExp(r'([+-])(\d{2}):?(\d{2})$');
final RegExp _offsetWhole = RegExp(r'^([+-])(\d{2}):?(\d{2})$');
int? _offsetMinutes(Object? v) {
  final s = v == null ? '' : _jsString(v);
  final m = _offsetWhole.firstMatch(s) ?? (_instantShape.hasMatch(s) ? _offsetTail.firstMatch(s) : null);
  if (m == null) return null;
  return (m.group(1) == '-' ? -1 : 1) * (int.parse(m.group(2)!) * 60 + int.parse(m.group(3)!));
}

/// core's `zoneHHMM()`: the wall clock of an instant at a fixed UTC offset. Past the
/// ECMAScript time range the shifted Date is invalid and core prints 'NaN:NaN'.
String _zoneHHMM(DateTime t, int offsetMinutes) {
  final ms = t.millisecondsSinceEpoch + offsetMinutes * 60000;
  if (ms.abs() > _maxTimeMs) return 'NaN:NaN';
  return _hhmm(DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true));
}

bool _inBand(String now, String start, String end) => start.compareTo(end) <= 0
    ? (now.compareTo(start) >= 0 && now.compareTo(end) < 0)
    : (now.compareTo(start) >= 0 || now.compareTo(end) < 0);

final RegExp _instantShape = RegExp(r'T\d{2}:\d{2}');
final RegExp _clockPrefix = RegExp(r'^\d{2}:\d{2}');
final RegExp _offsetClock = RegExp(r'T(\d{2}:\d{2})(?::\d{2}(?:\.\d+)?)?[+-]\d{2}:?\d{2}$');

/// The date-time strings `Date.parse` reads as ISO (ECMAScript's date-time string format
/// with V8's extensions): a 4-digit or signed 6-digit year, optional month and day,
/// then T/t, HH:mm, optional :ss and a fraction of any length, and an optional Z/z,
/// ±hh:mm or ±hhmm. Ranges are checked separately in [_isoInstant].
final RegExp _isoDateTime = RegExp(r'^(?:([+-])(\d{6})|(\d{4}))(?:-(\d{2})(?:-(\d{2}))?)?[Tt](\d{2}):(\d{2})'
    r'(?::(\d{2})(?:\.(\d+))?)?(?:([Zz])|([+-])(?:(\d{4})|(\d{2}):(\d{2})))?$');
final RegExp _leadingZeros = RegExp(r'^0+');

/// Days from 1970-01-01 to [y]-[m]-01, plus [d] - 1 (so day 31 of a 30-day month
/// rolls over, as ECMAScript's MakeDay does).
int _daysFromCivil(int y, int m, int d) {
  final yy = m <= 2 ? y - 1 : y;
  final era = (yy >= 0 ? yy : yy - 399) ~/ 400;
  final yoe = yy - era * 400;
  final doy = (153 * ((m + 9) % 12) + 2) ~/ 5 + d - 1;
  final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
  return era * 146097 + doe - 719468;
}

/// V8's ReadMilliseconds: the fraction's first three digits, read from the numeral's
/// value (at most 9 significant digits after leading zeros) and its full length.
int _fractionMillis(String digits) {
  final significant = digits.replaceFirst(_leadingZeros, '');
  var number = significant.isEmpty ? 0 : int.parse(significant.length > 9 ? significant.substring(0, 9) : significant);
  var length = digits.length;
  if (length == 1) {
    number *= 100;
  } else if (length == 2) {
    number *= 10;
  } else if (length > 3) {
    if (length > 9) length = 9;
    var factor = 1;
    while (length > 3) {
      factor *= 10;
      length--;
    }
    number ~/= factor;
  }
  return number;
}

const int _maxTimeMs = 8640000000000000; // ECMAScript TimeClip bound
const int _msPerDay = 86400000;

/// The instant `Date.parse(s)` (V8) gives for an ISO date-time string, or null when it
/// gives NaN. Mirrors V8's ES5 date-time parser: a string holding a date-time 'T' is
/// either this format, with every range valid, or NaN. Out of range: month outside
/// 1–12, day outside 1–31, hour above 24 (24 only as 24:00[:00[.0…]]), minute or second
/// above 59, offset hour above 23 or minute above 59, the year -000000, or a result
/// beyond ±8.64e15 ms. Day 31 of a shorter month rolls into the next month. Without
/// an offset the time is device-local.
DateTime? _isoInstant(String s) {
  final m = _isoDateTime.firstMatch(s);
  if (m == null) return null;
  int n(int g, [int fallback = 0]) => m.group(g) == null ? fallback : int.parse(m.group(g)!);
  final year = m.group(1) == null ? n(3) : (m.group(1) == '-' ? -n(2) : n(2));
  if (m.group(1) == '-' && n(2) == 0) return null;
  final month = n(4, 1);
  final day = n(5, 1);
  final hour = n(6);
  final minute = n(7);
  final second = n(8);
  final fraction = m.group(9);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (hour > 24 || minute > 59 || second > 59) return null;
  final fractionNonZero = fraction != null && fraction.replaceFirst(_leadingZeros, '').isNotEmpty;
  if (hour == 24 && (minute > 0 || second > 0 || fractionNonZero)) return null;
  final millis = fraction == null ? 0 : _fractionMillis(fraction);
  final wall = (_daysFromCivil(year, month, day) * _msPerDay) + hour * 3600000 + minute * 60000 + second * 1000 + millis;

  int? offsetMinutes;
  if (m.group(10) != null) {
    offsetMinutes = 0;
  } else if (m.group(11) != null) {
    final int oh;
    final int om;
    if (m.group(12) != null) {
      oh = n(12) ~/ 100;
      om = n(12) % 100;
    } else {
      oh = n(13);
      om = n(14);
    }
    if (oh > 23 || om > 59) return null;
    offsetMinutes = (m.group(11) == '-' ? -1 : 1) * (oh * 60 + om);
  }

  if (offsetMinutes != null) {
    final utc = wall - offsetMinutes * 60000;
    if (utc.abs() > _maxTimeMs) return null;
    return DateTime.fromMillisecondsSinceEpoch(utc, isUtc: true);
  }
  // Device-local wall clock: V8 rejects a wall time beyond the range plus a month
  // before converting, and the conversion itself must land inside the range.
  if (wall.abs() > _maxTimeMs + 30 * _msPerDay) return null;
  try {
    final local = DateTime(year, month, day, hour, minute, second, millis);
    return local.millisecondsSinceEpoch.abs() > _maxTimeMs ? null : local;
  } on ArgumentError {
    return null;
  }
}

/// The instant an ISO date-time string names, or null when core's `isInstant` is false
/// (it needs a 'T' + HH:MM and a successful `Date.parse`). A string without an offset
/// is read as device-local time, as `Date.parse` does.
///
/// Known deviation: V8 falls back to a legacy parser for strings that are not ISO
/// date-times, and that parser accepts a few shapes where the 'T' ends a time-zone
/// or month word, e.g. '2026-09-17 GMT10:30'. Core (on V8) treats those as instants;
/// this port does not.
DateTime? _instant(Object? v) {
  final s = _jsString(v);
  if (!_instantShape.hasMatch(s)) return null;
  return _isoInstant(s);
}

/// An API time value as HH:MM. 'HH:MM[:SS]' passes through; an ISO string with an
/// explicit offset shows the wall clock at that offset; a UTC instant ('...Z') is
/// shown in device time.
String? _clockOf(Object? v) {
  if (v == null || v == '') return null;
  final s = _jsString(v);
  if (_clockPrefix.hasMatch(s)) return s.substring(0, 5);
  final m = _offsetClock.firstMatch(s);
  if (m != null) return m.group(1);
  final t = _instant(s);
  return t == null ? null : _deviceHHMM(t);
}

/// Is "now" inside [start, end)? Instants compare exactly; otherwise HH:MM compares on
/// the device clock, wrapping past midnight when start > end.
bool _activeNow(Object? start, Object? end) {
  final s = _instant(start);
  final e = _instant(end);
  if (s != null && e != null) {
    final n = DateTime.now();
    return !n.isBefore(s) && n.isBefore(e);
  }
  final a = _clockOf(start);
  final b = _clockOf(end);
  return a != null && b != null && _inBand(_deviceHHMM(DateTime.now()), a, b);
}

/// JS `Object.keys(o)` order: array-index keys ascending, then insertion order.
List<String> _objectKeys(Map<dynamic, dynamic> o) {
  final keys = o.keys.map((k) => '$k').toList();
  bool isIndex(String k) {
    final n = int.tryParse(k);
    return n != null && n >= 0 && n < 4294967295 && '$n' == k;
  }

  final idx = keys.where(isIndex).toList()..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
  return [...idx, ...keys.where((k) => !isIndex(k))];
}

List<dynamic> _listOr(Object? v) => v is List ? v : const [];

// ---- adapters ---------------------------------------------------------------

CardVM _adaptDailyHoroscope(Map<String, dynamic> d) {
  // Production adds per-area predictions.{career,finance,health,relationship}.text;
  // the sandbox returns neither predictions nor categories.
  final cats = _or(_or(d['categories'], d['predictions']), const <String, dynamic>{});
  // Object.keys(cats): an object's keys, an array's or a string's indices (a string
  // yields its UTF-16 units); a number or boolean has none.
  final entries = <(String, Object?)>[
    if (cats is Map)
      for (final k in _objectKeys(cats)) (k, cats[k])
    else if (cats is List)
      for (var i = 0; i < cats.length; i++) ('$i', cats[i])
    else if (cats is String)
      for (var i = 0; i < cats.length; i++) ('$i', cats[i]),
  ];
  final sections = <Section>[];
  for (final (k, c) in entries) {
    final text = _str(_truthy(c) && _isObject(c) ? _get(c, 'text') : c);
    if (text != null && text.isNotEmpty) sections.add(Section(_cap(k), text));
  }
  final lucky = d['lucky_number'] ?? d['luckyNumber'];
  final color = _str(_or(d['lucky_color'], d['luckyColor']));
  final match = _str(_or(d['compatibility'], d['compatibleSign']));
  final badges = <LabelValue>[
    if (lucky != null) LabelValue('Lucky #', _jsString(lucky)),
    if (color != null && color.isNotEmpty) LabelValue('Color', color),
    if (_truthy(d['mood'])) LabelValue('Mood', _jsString(d['mood'])),
    if (match != null && match.isNotEmpty) LabelValue('Match', match),
  ];
  final symbol = _truthy(d['symbol']) ? '${_jsString(d['symbol'])} ' : '';
  final prediction = d['prediction'];
  return CardVM(
    title: '$symbol${_cap(d['sign'])} — ${_cap(_or(d['period'], 'daily'))}',
    subtitle: _str(d['date']),
    badges: badges,
    body: prediction is String ? prediction : null,
    sections: sections,
  );
}

ListVM _adaptPanchang(Map<String, dynamic> d) {
  final items = <LabelValue>[];
  void row(String label, Object? value, [Object? hint]) {
    if (value != null && value != '') {
      items.add(LabelValue(label, _jsString(value), hint: _truthy(hint) ? _jsString(hint) : null));
    }
  }

  final tithiRaw = d['tithi'];
  final Object? tithi = _isObject(tithiRaw)
      ? [_nameOf(_get(tithiRaw, 'paksha')), _get(tithiRaw, 'name')].where(_truthy).map(_jsString).join(' ')
      : tithiRaw;
  final yogaRaw = d['yoga'];
  final Object? yoga = _isObject(yogaRaw) ? yogaRaw : null;
  // sunrise/muhurta are objects only when the caller asks for ?include=sunrise,muhurta
  final Object? sun = _isObject(d['sunrise']) ? d['sunrise'] : {'sunrise': d['sunrise'], 'sunset': d['sunset']};
  final Object? mu = _isObject(d['muhurta']) ? d['muhurta'] : const <String, dynamic>{};
  // Sunrise/sunset carry the place's offset while muhurta windows are UTC instants:
  // show every row at the place's offset so the card reads in one zone.
  final zone = _offsetMinutes(_get(sun, 'sunrise')) ?? _offsetMinutes(_get(sun, 'sunset')) ?? _offsetMinutes(d['timezone']);
  String? at(Object? v) {
    final t = zone == null ? null : _instant(v);
    return t != null ? _zoneHHMM(t, zone!) : _clockOf(v);
  }

  String? span(Object? v) {
    if (v == null) return null;
    if (!_isObject(v)) return _jsString(v);
    final a = at(_get(v, 'start'));
    final b = at(_get(v, 'end'));
    return (a != null && a.isNotEmpty && b != null && b.isNotEmpty) ? '$a–$b' : null;
  }

  row('Tithi', tithi);
  row('Nakshatra', _nameOf(d['nakshatra']));
  row('Yoga', _nameOf(yogaRaw), _and(yoga, _get(yoga, 'quality')));
  row('Karana', _nameOf(d['karana']));
  row('Day', _and(d['vaara'], _get(d['vaara'], 'englishName')));
  row('Sunrise', at(_get(sun, 'sunrise')));
  row('Sunset', at(_get(sun, 'sunset')));
  row('Rahu Kaal', span(_get(mu, 'rahu_kaal') ?? d['rahu_kaal']));
  row('Gulika Kaal', span(_get(mu, 'gulika_kaal') ?? d['gulika_kaal']));

  // str(d.date) || str(d.dayBasis?.date) || (d.datetime ? String(d.datetime).slice(0, 10) : undefined)
  // datetime is UTC: from midnight to 05:30 in India it names the day before the one answered for.
  final datetime = d['datetime'];
  String? subtitle = _str(d['date']) ?? _str(_get(d['dayBasis'], 'date'));
  if (subtitle == null || subtitle.isEmpty) {
    if (_truthy(datetime)) {
      final s = _jsString(datetime);
      subtitle = s.length > 10 ? s.substring(0, 10) : s;
    } else {
      subtitle = null;
    }
  }
  return ListVM(title: 'Panchang', subtitle: subtitle, items: items);
}

TimingVM _adaptChoghadiya(Map<String, dynamic> d) {
  final periods = d['choghadiya'] is List
      ? d['choghadiya'] as List
      : [..._listOr(_or(d['day'], const [])), ..._listOr(_or(d['night'], const []))];
  final bands = <TimingBand>[];
  for (final p in periods) {
    final c = _isObject(_get(p, 'choghadiya')) ? _get(p, 'choghadiya') : const <String, dynamic>{};
    // startsAt and endsAt carry the place's offset. start and end are UTC, which would print the viewer's own clock.
    final a = _clockOf(_or(_get(p, 'startsAt'), _get(p, 'start')));
    final b = _clockOf(_or(_get(p, 'endsAt'), _get(p, 'end')));
    final label = _jsString(_or(_or(_or(_get(c, 'name'), _get(p, 'name')), _get(p, 'period')), ''));
    final range = (a != null && a.isNotEmpty && b != null && b.isNotEmpty) ? '$a–$b' : '';
    if (label.isEmpty || range.isEmpty) continue;
    bands.add(TimingBand(
      label,
      range,
      quality: _str(_or(_get(c, 'vpiType'), _get(p, 'quality'))),
      active: _activeNow(_get(p, 'start'), _get(p, 'end')),
    ));
  }
  return TimingVM(title: 'Choghadiya', subtitle: _str(d['date']), bands: bands);
}

// ---- watch / glance adapters (one datum, glanceable) ----
GlanceVM _adaptRahuKaal(Map<String, dynamic> d) {
  final rk = _or(_or(d['rahu_kaal'], d['rahuKaal']), d);
  final start = _get(rk, 'start');
  final end = _get(rk, 'end');
  final s = _instant(start);
  final e = _instant(end);
  // Production can return an empty window (start == end) late in the day: show none.
  final empty = s != null && e != null && e.millisecondsSinceEpoch <= s.millisecondsSinceEpoch;
  final a = empty ? null : _clockOf(start);
  final b = empty ? null : _clockOf(end);
  final ok = a != null && a.isNotEmpty && b != null && b.isNotEmpty;
  String? mins;
  final duration = _get(rk, 'duration_minutes');
  if (!empty) {
    if (duration != null) {
      mins = _jsString(duration);
    } else if (s != null && e != null) {
      // Date.parse works in whole milliseconds
      mins = _numText(_jsRound((e.millisecondsSinceEpoch - s.millisecondsSinceEpoch) / 60000));
    }
  }
  return GlanceVM(
    title: 'Rahu Kaal',
    glyph: '☊',
    value: ok ? '$a–$b' : '—',
    sub: mins != null ? '$mins min' : null,
    footnote: ok && _activeNow(start, end) ? 'Active now · avoid new starts' : 'Inauspicious window',
    tone: 'bad',
  );
}

GlanceVM _adaptMoonPhase(Map<String, dynamic> d) {
  final phase = _jsString(_or(_or(d['phaseName'], d['phase']), ''))
      .replaceAll('_', ' ')
      .replaceAllMapped(RegExp(r'\b\w'), (m) => m.group(0)!.toUpperCase());
  final illumRaw = d['illuminationPct'] ?? d['illumination'] ?? '';
  final illum = _parseFloat(_jsString(illumRaw).replaceFirst('%', ''));
  final place = [d['moon_sign'], d['moon_nakshatra']].where(_truthy).map(_jsString).join(' · ');
  final days = d['daysSinceNew'];
  final day = days is num ? '${_numText(days.toDouble().floorToDouble())} days since new moon' : null;
  final foot = place.isNotEmpty ? place : day;
  return GlanceVM(
    title: 'Moon',
    glyph: '☽',
    value: phase.isNotEmpty ? phase : '—',
    sub: illum.isFinite ? '${_numText(_jsRound(illum))}% lit' : null,
    footnote: foot,
    tone: 'neutral',
  );
}

ListVM _adaptNumerology(Map<String, dynamic> d) {
  final it = _or(d['interpretation'], const <String, dynamic>{});
  final keywords = _get(it, 'keywords');
  final items = <LabelValue>[
    LabelValue('Life Path', _jsString(d['lifePathNumber'] ?? '—'), hint: _truthy(keywords) ? _jsString(keywords) : null),
  ];
  for (final s in _listOr(_or(_get(it, 'strengths'), const [])).take(5)) {
    items.add(LabelValue('Strength', _jsString(s)));
  }
  return ListVM(title: 'Numerology', items: items);
}

CardsVM _adaptTarotDraw(Map<String, dynamic> d) {
  final r = _or(d['reading'], d);
  final cards = <TarotCard>[];
  for (final c in _listOr(_or(_get(r, 'cards'), const []))) {
    final card = _or(_get(c, 'card'), c);
    final pos = _or(_get(c, 'position'), const <String, dynamic>{});
    final kwList = _get(card, 'keywords');
    final String? kw = kwList is List ? kwList.take(3).map((e) => e == null ? '' : _jsString(e)).join(', ') : null;
    final reversed = _get(c, 'isReversed') ?? _get(c, 'reversed') ?? _get(card, 'reversed');
    cards.add(TarotCard(
      _jsString(_or(_get(card, 'name'), '')),
      position: _str(_get(pos, 'name')),
      reversed: _truthy(reversed),
      // str(c.interpretation) || str(pos.meaning) || kw
      meaning: _or(_or(_str(_get(c, 'interpretation')), _str(_get(pos, 'meaning'))), kw) as String?,
    ));
  }
  final spread = _get(r, 'spread');
  return CardsVM(title: _jsString(_or(_and(spread, _get(spread, 'name')), 'Tarot')), cards: cards);
}

ChartVM _adaptBirthChart(Map<String, dynamic> d) {
  final ascRaw = d['ascendant'];
  final asc = _isObject(ascRaw) ? _or(_get(ascRaw, 'sign'), _get(ascRaw, 'rashi')) : ascRaw;
  final planets = <Planet>[];
  for (final p in _listOr(_or(d['planets'], const []))) {
    // core copies name/sign/house through unchanged; a Dart Planet needs a String
    // name/sign and an integral house, so other values are coerced (house: dropped).
    final name = _get(p, 'name');
    final sign = _get(p, 'sign');
    final degree = _get(p, 'degree');
    final house = _get(p, 'house');
    planets.add(Planet(
      name == null ? '' : _jsString(name),
      sign == null ? '' : _jsString(sign),
      degree: degree is num ? degree.toDouble() : null,
      house: house is int ? house : (house is double && house == house.truncateToDouble() && house.isFinite ? house.toInt() : null),
    ));
  }
  // A date without a time is cast for 12:00 local; production says so in precisionNote.
  final note = _truthy(d['precisionDegraded']) ? _str(d['precisionNote']) : null;
  return ChartVM(
    title: 'Birth Chart',
    subtitle: note != null && note.isNotEmpty ? note : null,
    ascendant: _str(asc),
    planets: planets,
  );
}

/// Ashtakoota guna milan: total_points of maximum_points (36), plus the 8 kootas.
ScoreVM _adaptCompatibility(Map<String, dynamic> d) {
  final m = _or(_or(d['match'], d['result']), d);
  final maxN = _numberEither(m, 'maximum_points', 'max_points');
  final max = _truthy(maxN) ? maxN : 36.0;
  final total = _numberEither(m, 'total_points', 'total');
  final pct = _numberAt(m, 'percentage');
  final raw = pct.isFinite ? pct : (total.isFinite ? (total / max) * 100 : 0.0);
  final score = _jsRound(raw).clamp(0.0, 100.0).toDouble();
  final label = _or(_or(_get(m, 'recommendation'), _get(m, 'match_result')), _get(m, 'verdict'));
  final kootas = _get(m, 'guna_kootas') is List
      ? _get(m, 'guna_kootas') as List
      : (_get(m, 'kootas') is List ? _get(m, 'kootas') as List : const []);
  final factors = <ScoreFactor>[];
  for (final k in kootas) {
    final kMaxN = _numberEither(k, 'maximum_points', 'max');
    final kMax = _truthy(kMaxN) ? kMaxN : 0.0;
    final got = _numberEither(k, 'points', 'score');
    final fScore = kMax > 0 && got.isFinite ? _jsRound((got / kMax) * 100).clamp(0.0, 100.0).toDouble() : 0.0;
    final fLabel = _jsString(_or(_get(k, 'name'), ''));
    if (fLabel.isNotEmpty) factors.add(ScoreFactor(fLabel, fScore));
  }
  return ScoreVM(
    title: 'Compatibility',
    score: score,
    label: _truthy(label) ? _jsString(label) : null,
    factors: factors,
  );
}

// ---- widget registry --------------------------------------------------------
// Every prodPath is a path in the public OpenAPI document, and every sandboxPath is
// '/sandbox' + prodPath without '/v2'. adapt() maps the response `data` to a
// view-model.
// GET widgets send `input` as query parameters; POST widgets send it as the JSON body
// (after requestInput()).
final Map<String, WidgetSpec> widgets = {
  'daily-horoscope': const WidgetSpec(
    title: 'Daily Horoscope', primitive: 'card', status: 'ready', pathParams: ['sign'],
    endpoint: Endpoint('GET', '/sandbox/astrology/horoscope/{sign}', '/v2/astrology/horoscope/{sign}'),
    adapt: _adaptDailyHoroscope,
  ),
  'panchang': const WidgetSpec(
    title: 'Panchang', primitive: 'list', status: 'ready',
    endpoint: Endpoint('GET', '/sandbox/astrology/panchang/today', '/v2/astrology/panchang/today'),
    anchorNow: true,
    adapt: _adaptPanchang,
  ),
  'choghadiya': const WidgetSpec(
    title: 'Choghadiya', primitive: 'timing', status: 'ready',
    endpoint: Endpoint('GET', '/sandbox/astrology/choghadiya', '/v2/astrology/choghadiya'),
    anchorNow: true,
    adapt: _adaptChoghadiya,
  ),
  // ---- watch / glance widgets (one datum, glanceable) ----
  'rahu-kaal': const WidgetSpec(
    title: 'Rahu Kaal', primitive: 'glance', status: 'ready',
    endpoint: Endpoint('GET', '/sandbox/astrology/rahu-kaal', '/v2/astrology/rahu-kaal'),
    anchorNow: true,
    adapt: _adaptRahuKaal,
  ),
  'moon-phase': const WidgetSpec(
    title: 'Moon', primitive: 'glance', status: 'ready',
    endpoint: Endpoint('GET', '/sandbox/daily/moon-phase', '/v2/daily/moon-phase'),
    adapt: _adaptMoonPhase,
  ),
  'numerology': const WidgetSpec(
    title: 'Numerology', primitive: 'grid', status: 'ready',
    endpoint: Endpoint('POST', '/sandbox/astrology/numerology/life-path', '/v2/astrology/numerology/life-path'),
    requiredInput: [['birthDate', 'dateOfBirth', 'date', 'datetime']],
    inputExample: {'birthDate': '1990-05-15'},
    adapt: _adaptNumerology,
  ),
  'tarot-draw': const WidgetSpec(
    title: 'Tarot', primitive: 'cards', status: 'ready',
    endpoint: Endpoint('POST', '/sandbox/tarot/draw/three-card', '/v2/tarot/draw/three-card'),
    inputExample: {'question': 'What should I focus on this week?'},
    adapt: _adaptTarotDraw,
  ),
  'birth-chart': const WidgetSpec(
    title: 'Birth Chart', primitive: 'chart', status: 'ready',
    endpoint: Endpoint('POST', '/sandbox/astrology/birth-chart', '/v2/astrology/birth-chart'),
    requiredBirth: [''],
    inputExample: {'datetime': '1990-05-15T10:30:00', 'latitude': 19.076, 'longitude': 72.8777, 'timezone': '+05:30'},
    adapt: _adaptBirthChart,
  ),
  'compatibility': const WidgetSpec(
    title: 'Compatibility', primitive: 'score', status: 'ready',
    endpoint: Endpoint('POST', '/sandbox/astrology/ashtakoot-match', '/v2/astrology/ashtakoot-match'),
    requiredBirth: ['male', 'female'],
    inputExample: {
      'male': {'datetime': '1990-05-15T10:30:00', 'latitude': 19.076, 'longitude': 72.8777, 'timezone': '+05:30'},
      'female': {'datetime': '1992-08-20T06:15:00', 'latitude': 28.6139, 'longitude': 77.209, 'timezone': '+05:30'},
    },
    adapt: _adaptCompatibility,
  ),
};
