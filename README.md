# Vedika widgets for Flutter

Nine ready-made astrology widgets for iOS, Android and web: horoscope, panchang, choghadiya, Rahu Kaal, moon
phase, numerology, tarot, birth chart and compatibility. They take your colours and font, have a light and a
dark theme, and need no key to try.

Version 0.1.1. Needs Flutter 3.27 or newer.

## Start in five minutes

**1. Add the package.** It is installed from this repository; it is not on pub.dev.

```yaml
# pubspec.yaml
dependencies:
  vedika_widgets:
    git:
      url: https://github.com/vedika-io/vedika-widgets-flutter.git
      ref: v0.1.1
```

**2. Run** `flutter pub get`.

**3. Paste this** into `lib/main.dart` and run the app. It uses the free sandbox, which returns demo readings and
allows 10 calls a minute, 50 an hour and 100 a day. Past a limit a widget shows an error until the limit resets.

```dart
// lib/main.dart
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
```

For an Android release build, add `<uses-permission android:name="android.permission.INTERNET"/>` to
`android/app/src/main/AndroidManifest.xml` if your app does not have it yet.

## The widgets

| `type` | Shows | What it needs |
|---|---|---|
| `daily-horoscope` | The day's horoscope | `params`: `sign` (one of the twelve English names, `aries` if left out) |
| `panchang` | The day's panchang | Nothing. Optional place |
| `choghadiya` | Good and bad times of the day | Nothing. Optional place |
| `rahu-kaal` | Today's Rahu Kaal | Nothing. Optional place |
| `moon-phase` | The Moon's phase | Nothing |
| `numerology` | Life path number | `birthDate` |
| `tarot-draw` | Three tarot cards | Nothing. Optional `question` |
| `birth-chart` | The birth chart | Birth details |
| `compatibility` | Match score | `male` and `female`, each with birth details |

Everything except `sign` goes in `input`.

- **Birth details** are `datetime`, `latitude`, `longitude` and `timezone`, as in the example above. You can
  leave `timezone` out only when `datetime` carries its own offset, such as `1990-05-15T10:30:00+05:30`.
- **A place** is `latitude`, `longitude` and `timezone`. Without one the reading is for New Delhi.
- If something required is missing, the widget says so and sends no request.

There are two ways to draw them, with the same `type`, `params`, `input`, `theme` and `provider`:

- `VedikaWidget` draws the full design: chart, score ring, cards and time bands.
- `CustomerWidget` is a compact text panel that follows your app's font.

## Your colours, light and dark

A theme is one map. Only `seed` is worth setting on day one.

| Key | Meaning |
|---|---|
| `seed` | Your accent colour, `#rrggbb` |
| `mode` | `light` or `dark` |
| `neutral` | The colour that tints backgrounds and borders |
| `radius` | Corner radius, a number |
| `skin` | `gond` (decorated) or `minimal`. Used by `VedikaWidget` |
| `fontFamily` | A font your app bundles. Used by `CustomerWidget` and `CustomerThemePicker` |
| `overrides` | Exact colours for single roles, such as `{'surface': '#ffffff'}` |

Text colours are adjusted so they stay readable on your accent. Colours you set in `overrides` are used as they
are, so check those yourself.

- **Let your users choose:** show `CustomerThemePicker(theme: theme, onChanged: ...)` as above. It changes only
  the accent and the mode and keeps your other settings. `VedikaThemePicker` also offers the skin.
- **Follow the phone:** set `mode` from `MediaQuery.platformBrightnessOf(context)`.

## White-label

The widgets draw no Vedika logo, link or "powered by" line. Pass a `CustomerDataProvider`, as in the example, and
the word Vedika does not appear in loading or error messages either. Removing attribution needs a paid plan;
see [LICENSE](LICENSE).

## Go live: keep the key on your server

Anyone who installs an app can read what is inside it, so your Vedika key must stay on your server. The app
calls your server, and your server adds the key. The kit helps: a key that starts with `vk_live_` or `vk_ent_`
is refused before any request is sent.

An app you ship needs a Vedika plan; trying the widgets on the free sandbox does not ([LICENSE](LICENSE)).

**1. On your server**, forward the widgets' calls:

```js
// server.mjs, Node 18 or newer. Run: VEDIKA_API_KEY=... node server.mjs
import { createServer } from 'node:http';

// The nine readings the widgets ask for, and nothing else.
const ALLOWED = [
  /^GET \/v2\/astrology\/horoscope\/[a-z]+$/,
  /^GET \/v2\/astrology\/(panchang\/today|choghadiya|rahu-kaal)$/,
  /^GET \/v2\/daily\/moon-phase$/,
  /^POST \/v2\/astrology\/(numerology\/life-path|birth-chart|ashtakoot-match)$/,
  /^POST \/v2\/tarot\/draw\/three-card$/,
];

// Replace this with your app's own session check. Until you do, every call is refused.
const isSignedIn = (request) => false;

createServer(async (request, response) => {
  const send = (status, body) =>
    response.writeHead(status, { 'Content-Type': 'application/json' }).end(body);
  try {
    if (!isSignedIn(request)) return send(401, '{"error":"Sign in first"}');
    const url = new URL(request.url, 'http://localhost');
    const path = url.pathname.replace(/^\/widgets/, '');
    if (!ALLOWED.some((rule) => rule.test(`${request.method} ${path}`))) return send(404, '{"error":"Not found"}');
    let body = '';
    for await (const chunk of request) {
      body += chunk;
      if (body.length > 10_000) return send(413, '{"error":"Too large"}');
    }
    const reply = await fetch(`https://api.vedika.io${path}${url.search}`, {
      method: request.method,
      headers: { Authorization: `Bearer ${process.env.VEDIKA_API_KEY}`, 'Content-Type': 'application/json' },
      body: request.method === 'POST' ? body : undefined,
    });
    send(reply.status, await reply.text());
  } catch {
    send(502, '{"error":"Try again"}');
  }
}).listen(8787);
```

Put it behind `https`, and limit how often one person can call it: every call is billed to your account. You
get a key at [vedika.io/pricing](https://vedika.io/pricing).

**2. In the app**, point the widgets at your server and send your own user's session:

```dart
import 'package:http/http.dart' as http; // add `http` to your pubspec.yaml

class SignedInClient extends http.BaseClient {
  SignedInClient(this.sessionToken);
  final String sessionToken; // your app's own session, never a Vedika key
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $sessionToken';
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

final provider = CustomerDataProvider(
  mode: 'prod',
  proxyUrl: 'https://your-server.example/widgets',
  client: SignedInClient(sessionToken),
);
```

`CustomerDataProvider` has no place for a Vedika key, and it accepts only an `https` address of your own. Add
`lang: 'hi'` for readings in Hindi. On the web, your server must also allow your site's origin.

## Run the example

```sh
git clone --branch v0.1.1 https://github.com/vedika-io/vedika-widgets-flutter.git
cd vedika-widgets-flutter/example
flutter create --project-name vedika_widgets_example --platforms ios,android,web .
flutter run                            # all nine widgets
flutter run -t lib/customer_app.dart   # the quick start above
```

The first one sends nine sandbox calls, so start it once a minute at most (the sandbox allows 10).

## Help

Questions and bugs: [vedika-community](https://github.com/vedika-io/vedika-community/issues). API documentation:
[vedika.io/docs](https://vedika.io/docs). Changes: [CHANGELOG.md](CHANGELOG.md). Licence: [LICENSE](LICENSE).
