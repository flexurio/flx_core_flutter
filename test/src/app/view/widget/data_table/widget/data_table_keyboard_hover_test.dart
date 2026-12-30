import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flx_core_flutter/src/app/view/widget/data_table/widget/data_table_keyboard_hover.dart';

void main() {
  group('DataTableKeyboardHover', () {
    Widget buildHarness({
      required int rowCount,
      required ValueChanged<int?> onChanged,
      int? initialHovered,
      bool enabled = true,
      bool wrapAround = false,
      bool autofocus = true,
    }) {
      var hovered = initialHovered;
      return MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return DataTableKeyboardHover(
                rowCount: rowCount,
                hoveredRowIndex: hovered,
                enabled: enabled,
                wrapAround: wrapAround,
                autofocus: autofocus,
                onHoveredRowChanged: (idx) {
                  setState(() => hovered = idx);
                  onChanged(idx);
                },
                child: SizedBox(
                  width: 300,
                  height: 200,
                  child: Text('hovered:$hovered'),
                ),
              );
            },
          ),
        ),
      );
    }

    testWidgets('navigates down and up and clamps at bounds', (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(rowCount: 3, onChanged: history.add),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 2);

      // Clamps at last row
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 2);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(history.last, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(history.last, 0);

      // Clamps at first row
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(history.last, 0);

      // Escape clears hover
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(history.last, isNull);
    });

    testWidgets('starts from last row on ArrowUp when hoveredRowIndex is null',
        (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(rowCount: 3, onChanged: history.add),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(history.last, 2);
    });

    testWidgets('wraps around when wrapAround is true', (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 2,
          initialHovered: 1,
          wrapAround: true,
          onChanged: history.add,
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(history.last, 1);
    });

    testWidgets('ignores arrow keys when disabled or rowCount is zero',
        (tester) async {
      final disabledHistory = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 3,
          enabled: false,
          onChanged: disabledHistory.add,
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(disabledHistory, isEmpty);

      final emptyHistory = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 0,
          onChanged: emptyHistory.add,
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(emptyHistory, isEmpty);
    });

    testWidgets('requests focus when tapping inside child', (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 2,
          autofocus: false,
          onChanged: history.add,
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history, isEmpty);

      await tester.tap(find.text('hovered:null'));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 0);
    });
  });
}
