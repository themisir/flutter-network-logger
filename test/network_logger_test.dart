// Apps that have not migrated yet must keep working.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:network_logger/network_logger.dart';
import 'package:network_logger/src/network_event.dart';

/// Host apps the logger UI must work in.
final Map<String, Widget Function(Widget home)> hosts = {
  'material_ui MaterialApp': (home) => MaterialApp(home: home),
  'flutter/material MaterialApp': (home) =>
      flutter_material.MaterialApp(home: home),
  'WidgetsApp without material localizations': (home) => WidgetsApp(
    color: const Color(0xFF673AB7),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, __) => builder(context),
    ),
    home: home,
  ),
};

NetworkEventList eventListWithOneCall() => NetworkEventList()
  ..add(
    NetworkEvent.now(
      request: Request(
        uri: 'https://example.com/todos',
        method: 'POST',
        headers: Headers([const MapEntry('accept', 'application/json')]),
        data: 'request-payload',
      ),
      response: Response(
        headers: Headers([const MapEntry('content-type', 'application/json')]),
        statusCode: 201,
        statusMessage: 'Created',
        data: {'id': 1},
      ),
    ),
  );

/// Lets route transitions finish without waiting on the 1 s tile timers.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> openLogsScreen(
  WidgetTester tester,
  Widget Function(Widget home) host,
  NetworkEventList eventList,
) async {
  await tester.pumpWidget(
    host(Center(child: NetworkLoggerButton(eventList: eventList))),
  );
  await tester.tap(find.byType(FloatingActionButton));
  await settle(tester);
}

void main() {
  for (final host in hosts.entries) {
    group(host.key, () {
      testWidgets('button opens the logs screen', (tester) async {
        await openLogsScreen(tester, host.value, NetworkEventList());

        expect(tester.takeException(), isNull);
        expect(find.text('Network Logs'), findsOneWidget);
      });

      testWidgets('logs screen renders when used as a page', (tester) async {
        await tester.pumpWidget(
          host.value(NetworkLoggerScreen(eventList: eventListWithOneCall())),
        );
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('Network Logs'), findsOneWidget);
        expect(find.text('https://example.com/todos'), findsOneWidget);
      });

      testWidgets('event opens details with request and response tabs', (
        tester,
      ) async {
        await openLogsScreen(tester, host.value, eventListWithOneCall());
        await tester.tap(find.text('POST'));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('Log Entry'), findsOneWidget);
        expect(find.text('request-payload'), findsOneWidget);

        await tester.tap(find.text('Response'));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('201'), findsOneWidget);
        expect(find.text('Created'), findsOneWidget);
      });

      testWidgets('long press on a body copies it and shows a snack bar', (
        tester,
      ) async {
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );

        await openLogsScreen(tester, host.value, eventListWithOneCall());
        await tester.tap(find.text('POST'));
        await settle(tester);
        await tester.longPress(find.text('request-payload'));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(copied, 'request-payload');
        expect(find.text('Copied to clipboard'), findsOneWidget);
      });

      testWidgets('overlay button opens the logs screen', (tester) async {
        await tester.pumpWidget(host.value(const _AttachOverlay()));
        // attachTo inserts the entry after a zero-duration delay.
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        await tester.tap(find.byType(FloatingActionButton));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('Network Logs'), findsOneWidget);
      });
    });
  }

  testWidgets('keeps the material localizations of the host app', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: NetworkLoggerScreen(eventList: NetworkEventList()),
      ),
    );
    await settle(tester);

    final context = tester.element(find.text('Network Logs'));
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Retour');
  });

  testWidgets('falls back to default material localizations when missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      hosts['WidgetsApp without material localizations']!(
        NetworkLoggerScreen(eventList: NetworkEventList()),
      ),
    );
    await settle(tester);

    final context = tester.element(find.text('Network Logs'));
    expect(
      MaterialLocalizations.of(context),
      isA<DefaultMaterialLocalizations>(),
    );
  });
}

class _AttachOverlay extends StatefulWidget {
  const _AttachOverlay();

  @override
  State<_AttachOverlay> createState() => _AttachOverlayState();
}

class _AttachOverlayState extends State<_AttachOverlay> {
  @override
  void initState() {
    super.initState();
    NetworkLoggerOverlay.attachTo(context);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
