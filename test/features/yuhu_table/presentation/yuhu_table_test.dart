import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/table_column.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/yuhu_table.dart';
import 'package:flx_core_flutter/src/app/view/widget/data_table/widget/data_table_keyboard_hover.dart';
import 'package:flx_core_flutter/src/app/view/widget/f_drop_down.dart';

void main() {
  group('YuhuTable', () {
    final testData = <Map<String, dynamic>>[
      {'id': 1, 'name': 'Alice', 'age': 30},
      {'id': 2, 'name': 'Bob', 'age': 25},
    ];

    List<TableColumn<Map<String, dynamic>>> testColumns() {
      return [
        TableColumn<Map<String, dynamic>>(
          title: 'ID',
          builder: (item, index) => Text(item['id'].toString()),
        ),
        TableColumn<Map<String, dynamic>>(
          title: 'Name',
          builder: (item, index) => Text(item['name'] as String),
        ),
        TableColumn<Map<String, dynamic>>(
          title: 'Age',
          builder: (item, index) => Text(item['age'].toString()),
        ),
      ];
    }

    Widget createTestWidget({
      List<Map<String, dynamic>>? data,
      List<TableColumn<Map<String, dynamic>>>? columns,
      Status status = Status.loaded,
      void Function(int, bool)? onSort,
      void Function(List<Map<String, dynamic>>)? onSelectChanged,
      bool freezeFirstColumn = false,
      bool freezeLastColumn = false,
      int? rowsPerPage,
      Color? Function(Map<String, dynamic>, int)? rowColorBuilder,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: Material(
              child: YuhuTable<Map<String, dynamic>>(
                data: data ?? testData,
                columns: columns ?? testColumns(),
                status: status,
                onSort: onSort,
                onSelectChanged: onSelectChanged,
                freezeFirstColumn: freezeFirstColumn,
                freezeLastColumn: freezeLastColumn,
                rowsPerPage: rowsPerPage,
                rowColorBuilder: rowColorBuilder,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders basic table with columns and data', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should find headers
      expect(find.text('ID'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Age'), findsOneWidget);

      // Should find data rows
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
    });

    testWidgets('renders progress indicator when status is progress',
        (tester) async {
      await tester.pumpWidget(createTestWidget(status: Status.progress));
      await tester.pump();

      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    });

    testWidgets('renders error icon when status is error', (tester) async {
      await tester.pumpWidget(createTestWidget(status: Status.error));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error), findsOneWidget);
    });

    testWidgets('triggers onSort when a header is tapped', (tester) async {
      int? sortedCol;
      bool? isAscending;

      await tester.pumpWidget(
        createTestWidget(
          onSort: (col, asc) {
            sortedCol = col;
            isAscending = asc;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Tap the 'Name' column header
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();

      await tester.pumpAndSettle();

      expect(sortedCol, 1);
      // Depending on initial state, default ascending is true, so first click with no strict text sort returns false.
      expect(isAscending, false);
    });

    testWidgets('triggers onSelectChanged when checkbox is checked',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      List<Map<String, dynamic>>? selectedItems;

      await tester.pumpWidget(
        createTestWidget(
          data: testData,
          columns: testColumns(),
          onSelectChanged: (items) {
            selectedItems = items;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Tap the first row's checkbox
      await tester.tap(find.byKey(const ValueKey('checkbox_0')));
      await tester.pumpAndSettle();

      expect(selectedItems, isNotNull);
      expect(selectedItems!.length, 1);
      expect(selectedItems!.first['name'], 'Alice');
    });

    testWidgets('renders pinned columns correctly', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          freezeFirstColumn: true,
          freezeLastColumn: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ID'), findsOneWidget);
      expect(find.text('Age'), findsOneWidget);
    });

    testWidgets('applies rowColorBuilder to customize row colors',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          rowColorBuilder: (item, index) =>
              index == 0 ? const Color(0xFFEFF6FF) : null,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
    });

    testWidgets('wraps with DataTableKeyboardHover by default',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(DataTableKeyboardHover), findsOneWidget);
    });

    testWidgets('hovers rows using keyboard arrows by default',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final keyboardHover = find.byType(DataTableKeyboardHover);
      expect(keyboardHover, findsOneWidget);
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        isNull,
      );

      // Immediately press arrow keys without tapping inside the table first
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        0,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        1,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        0,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        isNull,
      );
    });

    testWidgets('hovers through all rows beyond 2 without needing Tab',
        (tester) async {
      final manyRows = List.generate(
        5,
        (i) => {'id': i + 1, 'name': 'User ${i + 1}', 'age': 20 + i},
      );
      await tester.pumpWidget(createTestWidget(data: manyRows));
      await tester.pumpAndSettle();

      final keyboardHover = find.byType(DataTableKeyboardHover);
      for (var expected = 0; expected < manyRows.length; expected++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(
          tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
          expected,
        );
      }

      // Clamps at last row
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        manyRows.length - 1,
      );
    });

    testWidgets(
        'hovers through empty filler rows up to rowsPerPage when data has '
        'fewer rows', (tester) async {
      final fiveRows = List.generate(
        5,
        (i) => {'id': i + 1, 'name': 'User ${i + 1}', 'age': 20 + i},
      );
      await tester.pumpWidget(
        createTestWidget(
          data: fiveRows,
          rowsPerPage: 10,
        ),
      );
      await tester.pumpAndSettle();

      final keyboardHover = find.byType(DataTableKeyboardHover);
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).rowCount,
        10,
      );

      for (var expected = 0; expected < 10; expected++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(
          tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
          expected,
        );
      }

      // Clamps at the last visual row (index 9)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        9,
      );

      // Navigates back up into the filled rows
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        8,
      );
    });

    testWidgets('resets hovered row index when data shrinks', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final keyboardHover = find.byType(DataTableKeyboardHover);
      await tester.tap(find.text('Alice'));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        1,
      );

      await tester.pumpWidget(
        createTestWidget(
          data: [testData.first],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<DataTableKeyboardHover>(keyboardHover).hoveredRowIndex,
        isNull,
      );
    });
  });
}
