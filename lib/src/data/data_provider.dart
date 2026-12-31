/// data_provider.dart — sends the widgets' requests. Behaves as the kits' shared
/// JavaScript core ("core" below).
///
/// Widgets receive a provider; they never embed keys. Default targets the keyless
/// sandbox so example apps run with no credentials. Native has no CORS limitation,
/// so this calls the API directly.
///
/// Contract: provider.fetch(method, sandboxPath, prodPath, params: input) -> raw `data`
///   - mode 'sandbox' uses sandboxPath (no auth); 'prod' uses prodPath.
///   - prod needs an apiKey, unless [baseUrl] is your own proxy that adds the key.
///   - params go in the query string for GET (null values are dropped) and in the
///     JSON body otherwise.
///   - an apiKey is sent to whatever host baseUrl names, so that host must be https
///     (a relative path or http://localhost / http://127.0.0.1 is allowed for
///     development).
library;

import 'dart:convert';
import 'package:http/http.dart' as http;

/// A non-2xx response. The message carries the status only, never the backend body.
class VedikaApiException implements Exception {
  final String method;
  final String path;
  final int statusCode;
  const VedikaApiException(this.method, this.path, this.statusCode);

  String get message => 'vedika $method $path -> $statusCode';

  @override
  String toString() => message;
}

/// A request that got no HTTP response (connection refused, DNS failure, aborted).
///
/// The client's own [http.ClientException] prints the full request URL, and a GET
/// request carries the widget input (birth date, place) in its query string, so this
/// replaces it with a message that names only the method and path. It is still an
/// [http.ClientException], so existing `on http.ClientException` handlers catch it.
class VedikaNetworkException extends http.ClientException {
  final String method;
  final String path;
  VedikaNetworkException(this.method, this.path, String cause)
      : super('vedika $method $path -> ${cause.isEmpty ? 'network error' : cause}');

  @override
  String toString() => message;
}

class VedikaDataProvider {
  static const String defaultBaseUrl = 'https://api.vedika.io';

  final String mode; // 'sandbox' | 'prod'
  final String? apiKey;
  final String lang;
  final String baseUrl;
  final http.Client _client;

  /// [baseUrl] defaults to https://api.vedika.io. Pass your own proxy URL to keep the
  /// API key on your server; prod mode then works without [apiKey]. An [apiKey] is
  /// only accepted together with a [baseUrl] that is https, a relative path, or
  /// http://localhost / http://127.0.0.1 (throws [ArgumentError] otherwise).
  /// A live secret key (`vk_live_`, `vk_ent_`, `vk_admin_`) is always refused.
  VedikaDataProvider({
    String mode = 'sandbox',
    String? apiKey,
    String lang = 'en',
    String? baseUrl,
    http.Client? client,
  })  : mode = mode == 'prod' ? 'prod' : 'sandbox',
        apiKey = (apiKey == null || apiKey.isEmpty) ? null : apiKey,
        lang = lang.isEmpty ? 'en' : lang,
        baseUrl = _base(baseUrl),
        _client = client ?? http.Client() {
    if (this.apiKey != null && _liveSecretKey.hasMatch(this.apiKey!)) {
      throw ArgumentError('VedikaDataProvider: a live secret key must not be in an app. Use baseUrl to call through your own server.');
    }
    // A proxy counts only if something is left after trailing slashes are removed
    // (the web element strips them before core's check): '/' is no proxy.
    final proxied = baseUrl != null && baseUrl.replaceFirst(RegExp(r'/+$'), '').isNotEmpty;
    if (this.mode == 'prod' && this.apiKey == null && !proxied) {
      throw ArgumentError('VedikaDataProvider: prod mode requires apiKey or a proxy baseUrl');
    }
    // The key travels to whatever host baseUrl names: only https (or a relative or
    // local development base). Checked on the base as the web element passes it to
    // core, with trailing slashes removed (the stored [baseUrl]).
    if (this.apiKey != null && proxied && !_keySafeBase.hasMatch(this.baseUrl)) {
      throw ArgumentError('VedikaDataProvider: an apiKey is only sent to an https baseUrl');
    }
  }

  // Anyone who installs the app can read it, so a live key belongs on the customer's server.
  static final RegExp _liveSecretKey = RegExp(r'vk_(live|ent|admin)_', caseSensitive: false);
  static final RegExp _keySafeBase = RegExp(r'^(https://|/(?!/)|http://(localhost|127\.0\.0\.1)(:\d+)?(/|$))', caseSensitive: false);

  static String _base(String? url) {
    if (url == null || url.isEmpty) return defaultBaseUrl;
    final trimmed = url.replaceFirst(RegExp(r'/+$'), '');
    return trimmed.isEmpty ? defaultBaseUrl : trimmed;
  }

  /// A query value as core writes it: objects JSON-encoded, the rest as text (null
  /// values never reach here; they are dropped from the query).
  static String _queryValue(Object? v) {
    if (v is Map || v is List) return jsonEncode(v);
    if (v is int && (v > 9007199254740992 || v < -9007199254740992)) return _queryValue(v.toDouble());
    if (v is double && v.isFinite) {
      if (v == 0) return '0'; // -0 too
      // Dart prints JavaScript's shortest digits, plus '.0' on integral values.
      final s = v.toString();
      return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
    }
    return '$v';
  }

  /// Calls the widget endpoint and returns the response `data` (or the whole body when
  /// the response is not enveloped). [params] is the request input: query parameters
  /// for GET (a null value is left out), the JSON body for every other method. [lang] overrides the provider
  /// language for this call (sent in prod only).
  Future<Map<String, dynamic>> fetch(
    String method,
    String sandboxPath,
    String prodPath, {
    Map<String, dynamic> params = const {},
    String? lang,
  }) async {
    final path = mode == 'sandbox' ? sandboxPath : prodPath;
    final m = method.isEmpty ? 'GET' : method.toUpperCase();
    final useLang = (lang == null || lang.isEmpty) ? this.lang : lang;
    final headers = <String, String>{};
    if (mode == 'prod' && apiKey != null) headers['Authorization'] = 'Bearer $apiKey';
    final merged = Map<String, dynamic>.from(params);
    // lang only honored in prod (sandbox returns English)
    if (useLang != 'en' && mode == 'prod') merged['lang'] = useLang;

    var url = '$baseUrl$path';
    if (m == 'GET') {
      final qs = merged.entries
          .where((e) => e.value != null)
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(_queryValue(e.value))}')
          .join('&');
      if (qs.isNotEmpty) url += (url.contains('?') ? '&' : '?') + qs;
    }
    final Uri uri;
    try {
      uri = Uri.parse(url);
    } on FormatException {
      // the parser's message quotes the whole URL, query included
      throw FormatException('vedika $m $path -> invalid request URL');
    }
    http.Response res;
    try {
      if (m == 'GET') {
        res = await _client.get(uri, headers: headers);
      } else {
        // Content-Type only when there is a body.
        headers['Content-Type'] = 'application/json';
        final req = http.Request(m, uri)
          ..headers.addAll(headers)
          ..body = jsonEncode(merged);
        res = await http.Response.fromStream(await _client.send(req));
      }
    } on http.ClientException catch (e) {
      throw VedikaNetworkException(m, path, e.message);
    }
    if (res.statusCode < 200 || res.statusCode > 299) {
      // never surface the raw backend body in client UI: status only
      throw VedikaApiException(m, path, res.statusCode);
    }
    // Always UTF-8, whatever the Content-Type says (as fetch's res.json() does):
    // http before 1.4 decodes a charset-less application/json body as latin1.
    final Object? json;
    try {
      var text = utf8.decode(res.bodyBytes, allowMalformed: true);
      if (text.startsWith('\uFEFF')) text = text.substring(1);
      json = jsonDecode(text);
    } on FormatException {
      // the decoder's message quotes the body
      throw FormatException('vedika $m $path -> response is not JSON');
    }
    // Vedika envelopes payloads under { success, data, ... }
    final data = json is Map<String, dynamic> && json.containsKey('data') ? json['data'] : json;
    if (data is Map<String, dynamic>) return data;
    throw FormatException('vedika $m $path -> response data is not an object');
  }

  void close() => _client.close();
}
