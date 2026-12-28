import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flx_core_flutter/features/menu/presentation/widgets/menu_level_1.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class FakeStorage implements Storage {
  final Map<String, dynamic> _storage = {};

  @override
  dynamic read(String key) => _storage[key];

  @override
  Future<void> write(String key, dynamic value) async => _storage[key] = value;

  @override
  Future<void> delete(String key) async => _storage.remove(key);

  @override
  Future<void> clear() async => _storage.clear();

  @override
  Future<void> close() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeStorage fakeStorage;

  setUp(() {
    fakeStorage = FakeStorage();
    HydratedBloc.storage = fakeStorage;
    SidebarMenuDisplayBloc.instance = SidebarMenuDisplayBloc();
    SidebarPositionBloc.instance = SidebarPositionBloc();
  });

  final sampleMenu1 = Menu1(
    label: 'TRANSAKSI',
    menu: [
      Menu2(
        icon: Icons.dashboard,
        label: 'Dashboard',
        menu: [
          Menu3(label: 'Overview', home: const SizedBox()),
        ],
      ),
      Menu2(
        icon: Icons.shopping_cart,
        label: 'Purchasing',
        menu: [
          Menu3(label: 'Order', home: const SizedBox()),
        ],
      ),
    ],
  );

  group('SidebarMenuDisplay & Bloc Unit Tests', () {
    test('default display is iconsAndLabels with showMenuName true', () {
      final bloc = SidebarMenuDisplayBloc();
      expect(bloc.state, SidebarMenuDisplay.iconsAndLabels);
      expect(bloc.state.showMenuName, isTrue);
      expect(bloc.state.label, 'Icons & Labels');
    });

    test('can switch to iconsOnly with showMenuName false', () {
      final bloc = SidebarMenuDisplayBloc()..emit(SidebarMenuDisplay.iconsOnly);
      expect(bloc.state, SidebarMenuDisplay.iconsOnly);
      expect(bloc.state.showMenuName, isFalse);
      expect(bloc.state.label, 'Icons Only');
    });

    test('toJson and fromJson work correctly', () {
      final bloc = SidebarMenuDisplayBloc();
      final json = bloc.toJson(SidebarMenuDisplay.iconsOnly);
      expect(json, {'value': 'iconsOnly'});
      expect(bloc.fromJson(json!), SidebarMenuDisplay.iconsOnly);

      final jsonDefault = bloc.toJson(SidebarMenuDisplay.iconsAndLabels);
      expect(jsonDefault, {'value': 'iconsAndLabels'});
      expect(bloc.fromJson(jsonDefault!), SidebarMenuDisplay.iconsAndLabels);
    });
  });

  group('MenuLevel1 Widget Tests', () {
    testWidgets(
        'shows menu text label when collapsed and showMenuName is true '
        '(default)', (tester) async {
      MenuBloc.instance = MenuBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuLevel1(
              menu1: sampleMenu1,
              index: 0,
              isCollapsed: true,
              accountPermissions: const [],
              bypassPermission: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.dashboard), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Purchasing'), findsOneWidget);
    });

    testWidgets(
        'hides menu text label when collapsed and showMenuName is false',
        (tester) async {
      MenuBloc.instance = MenuBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuLevel1(
              menu1: sampleMenu1,
              index: 0,
              isCollapsed: true,
              accountPermissions: const [],
              bypassPermission: true,
              showMenuName: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.dashboard), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
      // Labels should not be visible as Text widgets
      expect(find.text('Dashboard'), findsNothing);
      expect(find.text('Purchasing'), findsNothing);
    });
  });

  group('AccountButton & Appearance Option Tests', () {
    testWidgets('Appearance option is hidden when withAppearance is false',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  AccountButton.showProfilePopUp(
                    context: context,
                    title: 'Admin Voltunes',
                    subtitle: 'AFS - AC',
                    onLogout: () {},
                    onChangePassword: (_) {},
                  );
                },
                child: const Text('Open Profile'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      expect(find.text('Appearance'), findsNothing);
    });

    testWidgets('Appearance option is shown when withAppearance is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  AccountButton.showProfilePopUp(
                    context: context,
                    title: 'Admin Voltunes',
                    subtitle: 'AFS - AC',
                    onLogout: () {},
                    onChangePassword: (_) {},
                    withAppearance: true,
                  );
                },
                child: const Text('Open Profile'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.byIcon(Icons.tune), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
    });
  });

  group('AppearanceDialog Tests', () {
    testWidgets('Appearance dialog renders correctly and saves selection',
        (tester) async {
      SidebarMenuDisplayBloc.instance = SidebarMenuDisplayBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showAppearanceDialog(context: context),
                child: const Text('Open Appearance'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Appearance'));
      await tester.pumpAndSettle();

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Sidebar Menu Display'), findsOneWidget);
      expect(
        find.text(
          'Choose whether to show or hide the menu names in the sidebar',
        ),
        findsOneWidget,
      );
      expect(find.text('Icons & Labels'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);

      // Tap trigger bar to expand options
      await tester.tap(find.text('Icons & Labels'));
      await tester.pumpAndSettle();

      // Both option cards are now displayed
      expect(find.text('Icons Only'), findsOneWidget);
      // trigger bar + option card
      expect(find.text('Icons & Labels'), findsNWidgets(2));

      // Tap the "Icons Only" card
      await tester.tap(find.text('Icons Only'));
      await tester.pumpAndSettle();

      // Trigger bar and selected card both show "Icons Only"
      expect(find.text('Icons Only'), findsNWidgets(2));

      // Tap Save
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        SidebarMenuDisplayBloc.instance.state,
        SidebarMenuDisplay.iconsOnly,
      );
    });

    testWidgets(
        'Appearance dialog allows changing sidebar position to top bar',
        (tester) async {
      SidebarPositionBloc.instance = SidebarPositionBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showAppearanceDialog(context: context),
                child: const Text('Open Appearance'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Appearance'));
      await tester.pumpAndSettle();

      expect(find.text('Sidebar Position'), findsOneWidget);
      expect(find.text('Sidebar'), findsOneWidget);

      // Tap trigger bar to expand position options
      await tester.tap(find.text('Sidebar'));
      await tester.pumpAndSettle();

      expect(find.text('Top Bar'), findsOneWidget);
      expect(find.text('Sidebar'), findsNWidgets(2));

      // Select Top Bar
      await tester.ensureVisible(find.text('Top Bar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Top Bar'));
      await tester.pumpAndSettle();

      expect(find.text('Top Bar'), findsNWidgets(2));

      // Save
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        SidebarPositionBloc.instance.state,
        SidebarPosition.topBar,
      );
    });
  });

  group('SidebarPosition & Bloc Unit Tests', () {
    test('default position is sidebar', () {
      final bloc = SidebarPositionBloc();
      expect(bloc.state, SidebarPosition.sidebar);
      expect(bloc.state.isSidebar, isTrue);
      expect(bloc.state.isTopBar, isFalse);
      expect(bloc.state.label, 'Sidebar');
    });

    test('can switch to topBar', () {
      final bloc = SidebarPositionBloc()..emit(SidebarPosition.topBar);
      expect(bloc.state, SidebarPosition.topBar);
      expect(bloc.state.isTopBar, isTrue);
      expect(bloc.state.isSidebar, isFalse);
      expect(bloc.state.label, 'Top Bar');
    });

    test('toJson and fromJson work correctly with safe fallback', () {
      final bloc = SidebarPositionBloc();
      final jsonTopBar = bloc.toJson(SidebarPosition.topBar);
      expect(jsonTopBar, {'value': 'topBar'});
      expect(bloc.fromJson(jsonTopBar!), SidebarPosition.topBar);

      final jsonSidebar = bloc.toJson(SidebarPosition.sidebar);
      expect(jsonSidebar, {'value': 'sidebar'});
      expect(bloc.fromJson(jsonSidebar!), SidebarPosition.sidebar);

      expect(bloc.fromJson({'value': 'unknown'}), SidebarPosition.sidebar);
      expect(bloc.fromJson({}), SidebarPosition.sidebar);
    });
  });

  group('MenuTopNav Widget Tests', () {
    testWidgets(
      'renders Menu1 items, opens sidebar-style dropdown with Menu2 icons '
      'and Menu3 submenus, supports collapse/expand, and selects Menu3',
      (tester) async {
        MenuBloc.instance = MenuBloc();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MenuTopNav(
                menu: [sampleMenu1],
                accountPermission: const [],
                bypassPermission: true,
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.dashboard), findsOneWidget);
        expect(find.text('TRANSAKSI'), findsOneWidget);
        expect(find.text('Dashboard'), findsNothing);
        expect(find.text('Overview'), findsNothing);

        // Open Menu1 dropdown
        await tester.tap(find.text('TRANSAKSI'));
        await tester.pumpAndSettle();

        // Both Menu2 sections (with icons) and Menu3 submenus are visible
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Purchasing'), findsOneWidget);
        expect(find.text('Overview'), findsOneWidget);
        expect(find.text('Order'), findsOneWidget);
        expect(find.byIcon(Icons.shopping_cart), findsOneWidget);

        // Collapse Dashboard section inside dropdown
        await tester.tap(find.text('Dashboard'));
        await tester.pumpAndSettle();
        expect(find.text('Overview'), findsNothing);
        expect(find.text('Order'), findsOneWidget);

        // Expand Dashboard section again
        await tester.tap(find.text('Dashboard'));
        await tester.pumpAndSettle();
        expect(find.text('Overview'), findsOneWidget);

        // Select Menu3 item and verify dropdown closes
        await tester.tap(find.text('Overview'));
        await tester.pumpAndSettle();

        expect(MenuBloc.instance.state.label, 'Overview');
        expect(MenuBloc.instance.state.menu2Expanded, 'TRANSAKSI#Dashboard');
        expect(find.text('Overview'), findsNothing);
      },
    );

    testWidgets(
      'renders Menu2 directly when Menu1 label is null',
      (tester) async {
        MenuBloc.instance = MenuBloc();
        final unlabeledMenu1 = Menu1(
          menu: sampleMenu1.menu,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MenuTopNav(
                menu: [unlabeledMenu1],
                accountPermission: const [],
                bypassPermission: true,
              ),
            ),
          ),
        );

        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Purchasing'), findsOneWidget);
      },
    );

    testWidgets('hides menu labels when showMenuName is false',
        (tester) async {
      MenuBloc.instance = MenuBloc();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuTopNav(
              menu: [sampleMenu1],
              accountPermission: const [],
              bypassPermission: true,
              showMenuName: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.dashboard), findsOneWidget);
      expect(find.text('TRANSAKSI'), findsNothing);
    });

    testWidgets('filters menu items by permission when bypassPermission false',
        (tester) async {
      MenuBloc.instance = MenuBloc();
      final restrictedMenu = Menu1(
        label: 'ADMIN',
        menu: [
          Menu2(
            icon: Icons.security,
            label: 'Security',
            menu: [
              Menu3(
                label: 'Roles',
                home: const SizedBox(),
                permission: 'admin.roles',
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuTopNav(
              menu: [restrictedMenu],
              accountPermission: const [],
              bypassPermission: false,
            ),
          ),
        ),
      );

      expect(find.text('ADMIN'), findsNothing);
      expect(find.text('Security'), findsNothing);
    });
  });
}
