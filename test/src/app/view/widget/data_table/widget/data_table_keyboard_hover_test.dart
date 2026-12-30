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
      bool globalNavigation = true,
      Widget? extraChild,
    }) {
      var hovered = initialHovered;
      return MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              if (extraChild != null) extraChild,
              StatefulBuilder(
                builder: (context, setState) {
                  return DataTableKeyboardHover(
                    rowCount: rowCount,
                    hoveredRowIndex: hovered,
                    enabled: enabled,
                    wrapAround: wrapAround,
                    autofocus: autofocus,
                    globalNavigation: globalNavigation,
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
            ],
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

    testWidgets(
        'navigates immediately without tapping table when globalNavigation is '
        'true', (tester) async {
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
      expect(history.last, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(history.last, isNull);
    });

    testWidgets(
        'requests focus when tapping inside child if globalNavigation is false',
        (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 2,
          autofocus: false,
          globalNavigation: false,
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

    testWidgets('ignores global arrow keys while an EditableText is focused',
        (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 2,
          autofocus: false,
          extraChild: const TextField(),
          onChanged: history.add,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history, isEmpty);
    });

    testWidgets('ignores global arrow keys when a modal dialog is open',
        (tester) async {
      final history = <int?>[];
      await tester.pumpWidget(
        buildHarness(
          rowCount: 2,
          autofocus: false,
          extraChild: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(title: Text('Dialog')),
              ),
              child: const Text('Open'),
            ),
          ),
          onChanged: history.add,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history, isEmpty);
    });

    testWidgets(
        'prevents arrow keys from moving focus from toolbar button into search '
        'TextField and reaches all rows', (tester) async {
      final history = <int?>[];
      final refreshFocusNode = FocusNode(debugLabel: 'Refresh');
      final searchFocusNode = FocusNode(debugLabel: 'Search');
      addTearDown(refreshFocusNode.dispose);
      addTearDown(searchFocusNode.dispose);

      await tester.pumpWidget(
        buildHarness(
          rowCount: 5,
          autofocus: false,
          extraChild: Column(
            children: [
              TextButton(
                focusNode: refreshFocusNode,
                onPressed: () {},
                child: const Text('Refresh'),
              ),
              TextField(focusNode: searchFocusNode),
            ],
          ),
          onChanged: history.add,
        ),
      );
      await tester.pumpAndSettle();

      refreshFocusNode.requestFocus();
      await tester.pump();
      expect(refreshFocusNode.hasFocus, isTrue);

      for (var expected = 0; expected < 5; expected++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(history.last, expected);
        expect(searchFocusNode.hasFocus, isFalse);
      }

      // Clamps at last row without escaping focus
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history.last, 4);
      expect(searchFocusNode.hasFocus, isFalse);

      // Navigates back up to row 0
      for (var expected = 3; expected >= 0; expected--) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(history.last, expected);
        expect(searchFocusNode.hasFocus, isFalse);
      }
    });

    testWidgets(
        'advances only one row per ArrowDown when a descendant inside child '
        'has focus', (tester) async {
      final history = <int?>[];
      var hovered = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return DataTableKeyboardHover(
                  rowCount: 5,
                  hoveredRowIndex: hovered,
                  onHoveredRowChanged: (idx) {
                    setState(() => hovered = idx ?? 0);
                    history.add(idx);
                  },
                  child: TextButton(
                    autofocus: true,
                    onPressed: () {},
                    child: Text('Row:$hovered'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history, [1]);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history, [1, 2]);
    });

    testWidgets(
      'ignores arrow keys while an EditableText inside child has focus',
      (tester) async {
      final history = <int?>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataTableKeyboardHover(
              rowCount: 3,
              hoveredRowIndex: 0,
              onHoveredRowChanged: history.add,
              child: const TextField(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(history, isEmpty);
    });
  });
}
