import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flx_core_flutter/src/app/view/widget/account_button.dart';

void main() {
  Widget buildTestApp({
    VoidCallback? onUpdateWeb,
    bool showChangePassword = true,
  }) {
    return MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => AccountButton.showProfilePopUp(
              context: context,
              title: 'User',
              subtitle: 'Role',
              onLogout: () {},
              onChangePassword: (_) {},
              showChangePassword: showChangePassword,
              onUpdateWeb: onUpdateWeb,
            ),
            child: const Text('Open profile'),
          ),
        ),
      ),
    );
  }

  testWidgets('shows Change Password by default', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();

    expect(find.text('Change Password'), findsOneWidget);
  });

  testWidgets('hides Change Password when disabled', (tester) async {
    await tester.pumpWidget(buildTestApp(showChangePassword: false));
    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();

    expect(find.text('Change Password'), findsNothing);
  });

  testWidgets('hides Update Web when no callback is provided', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();

    expect(find.text('Update Web'), findsNothing);
  });

  testWidgets('invokes callback and closes profile popup', (tester) async {
    var updateRequested = false;
    await tester.pumpWidget(
      buildTestApp(onUpdateWeb: () => updateRequested = true),
    );
    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Update Web'));
    await tester.pumpAndSettle();

    expect(updateRequested, isTrue);
    expect(find.byType(SimpleDialog), findsNothing);
  });
}
