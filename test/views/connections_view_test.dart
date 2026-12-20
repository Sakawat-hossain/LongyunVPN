import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:longyunvpn/l10n/l10n.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/views/connection/connections.dart';
import 'package:longyunvpn/views/connection/item.dart';

Widget _wrapTestApp(
  Widget child, {
  Brightness brightness = Brightness.dark,
  Size surfaceSize = const Size(1280, 800),
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF93C5FD),
    brightness: brightness,
  );
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: ProviderScope(
      child: MaterialApp(
        theme: ThemeData(colorScheme: scheme, useMaterial3: true),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: child,
      ),
    ),
  );
}

List<TrackerInfo> _sampleConnections() {
  final now = DateTime.now();
  return [
    TrackerInfo(
      id: 'c1',
      download: 18 * 1024 * 1024,
      upload: 1 * 1024 * 1024,
      start: now.subtract(const Duration(minutes: 2)),
      metadata: const Metadata(
        network: 'tcp',
        host: 'api.github.com',
        destinationIP: '140.82.114.6',
        destinationPort: '443',
        sourceIP: '127.0.0.1',
        sourcePort: '54321',
        process: 'chrome.exe',
      ),
      chains: const ['USA L07 | Hy2', 'Global'],
      rule: 'DOMAIN-SUFFIX',
      rulePayload: 'github.com',
    ),
    TrackerInfo(
      id: 'c2',
      download: 24 * 1024 * 1024,
      upload: 4 * 1024 * 1024,
      start: now.subtract(const Duration(minutes: 5)),
      metadata: const Metadata(
        network: 'udp',
        host: 'www.youtube.com',
        destinationIP: '142.250.190.78',
        destinationPort: '443',
        sourceIP: '127.0.0.1',
        sourcePort: '54322',
        process: 'chrome.exe',
      ),
      chains: const ['USA L07 | Hy2', 'Global'],
      rule: 'MATCH',
      rulePayload: '',
    ),
    TrackerInfo(
      id: 'c3',
      download: 2 * 1024 * 1024,
      upload: 512 * 1024,
      start: now.subtract(const Duration(minutes: 1)),
      metadata: const Metadata(
        network: 'tcp',
        host: 'dns.google',
        destinationIP: '8.8.8.8',
        destinationPort: '443',
        sourceIP: '127.0.0.1',
        sourcePort: '54323',
        process: 'LongyunCore.exe',
      ),
      chains: const ['DIRECT'],
      rule: 'IP-CIDR',
      rulePayload: '8.8.8.8/32',
    ),
  ];
}

void main() {
  testWidgets(
    'ConnectionsView shows summary metrics, filters TCP/UDP, searches, sorts, and handles keyword chips',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final items = _sampleConnections();
      final closedIds = <String>[];
      var closeAllCount = 0;

      await tester.pumpWidget(
        _wrapTestApp(
          ConnectionsView(
            fetchConnectionsOverride: () async => items,
            closeConnectionOverride: (id) async {
              closedIds.add(id);
            },
            closeAllOverride: () {
              closeAllCount++;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Summary metrics
      expect(find.text('Active Connections'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('44MB'), findsOneWidget);
      expect(find.text('5.5MB'), findsOneWidget);

      // All cards visible
      expect(find.text('api.github.com:443'), findsOneWidget);
      expect(find.text('www.youtube.com:443'), findsOneWidget);
      expect(find.text('dns.google:443'), findsOneWidget);
      expect(find.text('DIRECT'), findsOneWidget);

      // Filter UDP
      await tester.tap(find.text('UDP').first);
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('www.youtube.com:443'), findsOneWidget);
      expect(find.text('api.github.com:443'), findsNothing);

      // Back to All
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('api.github.com:443'), findsOneWidget);

      // Click DIRECT chain pill to add keyword chip filter
      await tester.tap(find.text('DIRECT'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('dns.google:443'), findsOneWidget);
      expect(find.text('api.github.com:443'), findsNothing);

      // Clear keyword filter
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);

      // Search box filtering
      await tester.enterText(find.byType(TextField), 'github');
      await tester.pumpAndSettle();
      expect(find.text('api.github.com:443'), findsOneWidget);
      expect(find.text('dns.google:443'), findsNothing);

      // Reset search
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      // Sort by Download -> youtube (24MB) should come first
      await tester.tap(find.text('Sort: Newest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Download').last);
      await tester.pumpAndSettle();
      final ytDy = tester.getTopLeft(find.text('www.youtube.com:443')).dy;
      final ghDy = tester.getTopLeft(find.text('api.github.com:443')).dy;
      expect(ytDy, lessThan(ghDy));

      // Pause / Resume live toggle
      await tester.tap(find.text('Live'));
      await tester.pumpAndSettle();
      expect(find.text('Paused'), findsOneWidget);
      await tester.tap(find.text('Paused'));
      await tester.pumpAndSettle();
      expect(find.text('Live'), findsOneWidget);

      // Close single connection button
      await tester.tap(find.byTooltip('Close').first);
      await tester.pumpAndSettle();
      expect(closedIds, isNotEmpty);

      // Close All button
      await tester.tap(find.text('Close All'));
      await tester.pumpAndSettle();
      expect(closeAllCount, 1);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ConnectionsView renders cleanly on narrow mobile light theme without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapTestApp(
        ConnectionsView(
          fetchConnectionsOverride: () async => _sampleConnections(),
        ),
        brightness: Brightness.light,
        surfaceSize: const Size(360, 780),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('api.github.com:443'), findsOneWidget);
    expect(find.text('www.youtube.com:443'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TrackerInfoDetailView renders grouped cards with copy actions', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final sample = _sampleConnections().first;
    await tester.pumpWidget(
      _wrapTestApp(
        Scaffold(body: TrackerInfoDetailView(trackerInfo: sample)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('api.github.com:443'), findsOneWidget);
    expect(find.text('DOMAIN-SUFFIX(github.com)'), findsOneWidget);
    expect(find.text('chrome.exe'), findsOneWidget);
    expect(find.text('USA L07 | Hy2'), findsOneWidget);
    expect(find.byIcon(Icons.content_copy_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
