import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/app/desktop_shell.dart';
import 'package:solace/design/motion/motion.dart';
import 'package:solace/design/widgets/chips_tabs.dart';

void main() {
  test('content measure scales with window width', () {
    expect(desktopContentMaxWidth(700), 720);
    expect(desktopContentMaxWidth(1000), 800);
    expect(desktopContentMaxWidth(1300), 920);
    expect(desktopContentMaxWidth(1600), 1080);
  });

  testWidgets('sidebar renders destinations and reports taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DesktopSidebar(
            destinations: const [
              DesktopDestination(
                label: 'Home',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
              ),
              DesktopDestination(
                label: 'Journal',
                icon: Icons.edit_note_outlined,
                selectedIcon: Icons.edit_note,
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (i) => tapped = i,
          ),
        ),
      ),
    );

    expect(find.text('Solace'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pump();
    expect(tapped, 1);
  });

  testWidgets('chip activates by keyboard (Enter)', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChipLabel(label: 'Low', onTap: () => taps++),
          ),
        ),
      ),
    );

    final focusable = find.byType(FocusableControl);
    expect(focusable, findsOneWidget);
    // Tab is the real keyboard path: it should land on the chip, then
    // Enter activates it.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 1);
  });
}
