import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:flx_core_flutter/src/app/view/widget/search_box/menu_tile.dart';
import 'package:flx_core_flutter/src/app/view/widget/search_box/search_dialog.dart';

void main() {
  final sampleMenus = <Menu1>[
    Menu1(
      label: 'Main',
      menu: [
        Menu2(
          label: 'Master',
          icon: Icons.folder,
          menu: [
            Menu3(label: 'Users', home: const SizedBox()),
            Menu3(label: 'Products', home: const SizedBox()),
            Menu3(label: 'Orders', home: const SizedBox()),
          ],
        ),
      ],
    ),
  ];

  Widget buildDialog({required void Function(Menu3, String) onTap}) {
    return MaterialApp(
      home: Scaffold(
        body: SearchDialog(
          menu: sampleMenus,
          permissions: const [],
          searchData: (_, __) => const [],
          onTap: onTap,
        ),
      ),
    );
  }

  void setDesktopSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  List<ItemList> getItems(WidgetTester tester) {
    return tester.widgetList<ItemList>(find.byType(ItemList)).toList();
  }

  group('SearchDialog keyboard navigation', () {
    testWidgets('navigates down/up, clamps at bounds, and opens on Enter', (
      tester,
    ) async {
      setDesktopSurface(tester);
      Menu3? selected;
      String? selectedGroup;
      await tester.pumpWidget(
        buildDialog(
          onTap: (menu3, menu2) {
            selected = menu3;
            selectedGroup = menu2;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Initially nothing hovered
      expect(getItems(tester).every((item) => !item.isHovered), isTrue);

      // ArrowDown -> index 0 (Users)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      var items = getItems(tester);
      expect(items[0].isHovered, isTrue);
      expect(items[1].isHovered, isFalse);
      expect(items[2].isHovered, isFalse);

      // ArrowDown -> index 1 (Products)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      items = getItems(tester);
      expect(items[0].isHovered, isFalse);
      expect(items[1].isHovered, isTrue);
      expect(items[2].isHovered, isFalse);

      // ArrowDown -> index 2 (Orders)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      items = getItems(tester);
      expect(items[2].isHovered, isTrue);

      // ArrowDown clamps at last item
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      items = getItems(tester);
      expect(items[2].isHovered, isTrue);

      // ArrowUp -> index 1 (Products)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      items = getItems(tester);
      expect(items[1].isHovered, isTrue);

      // Enter opens Products
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(selected?.label, 'Products');
      expect(selectedGroup, 'Master');
    });

    testWidgets('ArrowUp from no hover selects last item', (tester) async {
      setDesktopSurface(tester);
      await tester.pumpWidget(
        buildDialog(onTap: (_, __) {}),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();

      final items = getItems(tester);
      expect(items[0].isHovered, isFalse);
      expect(items[1].isHovered, isFalse);
      expect(items[2].isHovered, isTrue);
    });

    testWidgets('typing query resets hovered index and filters options', (
      tester,
    ) async {
      setDesktopSurface(tester);
      Menu3? selected;
      await tester.pumpWidget(
        buildDialog(onTap: (menu3, _) => selected = menu3),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(getItems(tester)[0].isHovered, isTrue);

      await tester.enterText(find.byType(TextField), 'ord');
      await tester.pump();

      final items = getItems(tester);
      expect(items.length, 1);
      expect(items[0].title, 'Orders');
      expect(items[0].isHovered, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(selected?.label, 'Orders');
    });
  });
}
