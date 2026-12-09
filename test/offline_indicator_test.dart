import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flx_core_flutter/src/app/view/widget/connection_status_indicator.dart';

void main() {
  group('ConnectionStatusIndicator', () {
    testWidgets('auto-hides online and offline status when requested', (
      tester,
    ) async {
      final controller = StreamController<List<ConnectivityResult>>.broadcast();
      addTearDown(controller.close);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                ConnectionStatusIndicator(
                  autoHide: true,
                  onlineHideDuration: const Duration(seconds: 1),
                  initialConnectivityCheck:
                      () async => [ConnectivityResult.wifi],
                  connectivityStream: controller.stream,
                  hasInternetConnection: () async => true,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Back Online'), findsOneWidget);
      final statusContainer = find.descendant(
        of: find.byType(ConnectionStatusIndicator),
        matching: find.byType(AnimatedContainer),
      );
      final onlineDecoration =
          tester.widget<AnimatedContainer>(statusContainer).decoration!
              as BoxDecoration;
      expect(
        onlineDecoration.boxShadow!.single.color,
        const Color(0xFF16A34A).withValues(alpha: 0.35),
      );
      final ignorePointerFinder = find.descendant(
        of: find.byType(ConnectionStatusIndicator),
        matching: find.byType(IgnorePointer),
      );
      final offstageFinder = find.descendant(
        of: find.byType(ConnectionStatusIndicator),
        matching: find.byType(Offstage),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(
        tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
        isTrue,
      );
      expect(tester.widget<Offstage>(offstageFinder).offstage, isTrue);

      controller.add([ConnectivityResult.none]);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('No Internet Connection'), findsOneWidget);
      final offlineDecoration =
          tester.widget<AnimatedContainer>(statusContainer).decoration!
              as BoxDecoration;
      expect(
        offlineDecoration.boxShadow!.single.color,
        const Color(0xFFD92D20).withValues(alpha: 0.35),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(
        tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
        isTrue,
      );
      expect(tester.widget<Offstage>(offstageFinder).offstage, isTrue);
    });

    testWidgets(
      'stays hidden when initially online, shows offline on disconnect, '
      'updates to online on reconnect, and auto-hides',
      (tester) async {
        final controller =
            StreamController<List<ConnectivityResult>>.broadcast();
        addTearDown(controller.close);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  ConnectionStatusIndicator(
                    onlineHideDuration: const Duration(seconds: 2),
                    initialConnectivityCheck:
                        () async => [ConnectivityResult.wifi],
                    connectivityStream: controller.stream,
                    hasInternetConnection: () async => true,
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final ignorePointerFinder = find.descendant(
          of: find.byType(ConnectionStatusIndicator),
          matching: find.byType(IgnorePointer),
        );
        expect(
          tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
          isTrue,
        );

        // Transition to Offline
        controller.add([ConnectivityResult.none]);
        await tester.pumpAndSettle();

        expect(find.text('No Internet Connection'), findsOneWidget);
        expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
        expect(
          tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
          isFalse,
        );

        // Transition back to Online
        controller.add([ConnectivityResult.wifi]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Back Online'), findsOneWidget);
        expect(find.byIcon(Icons.wifi_rounded), findsOneWidget);

        // Wait for auto-hide timer + reverse animation
        await tester.pump(const Duration(seconds: 2, milliseconds: 500));
        await tester.pumpAndSettle();

        expect(
          tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
          isTrue,
        );
      },
    );

    testWidgets(
      'shows offline indicator immediately when initialized offline',
      (tester) async {
        final controller =
            StreamController<List<ConnectivityResult>>.broadcast();
        addTearDown(controller.close);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  ConnectionStatusIndicator(
                    initialConnectivityCheck:
                        () async => [ConnectivityResult.none],
                    connectivityStream: controller.stream,
                    hasInternetConnection: () async => false,
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('No Internet Connection'), findsOneWidget);
        expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

        final ignorePointerFinder = find.descendant(
          of: find.byType(ConnectionStatusIndicator),
          matching: find.byType(IgnorePointer),
        );
        expect(
          tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
          isFalse,
        );
      },
    );
  });
}
