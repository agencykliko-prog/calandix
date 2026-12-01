import 'package:eventa/ui/widgets/pressable.dart';
import 'package:eventa/ui/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('un bouton s’atteint au clavier et s’active avec Entrée', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PillButton(
              label: 'Continuer',
              expand: false,
              onPressed: () => taps++,
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(taps, 2);
  });

  testWidgets('un bouton désactivé reste annoncé comme bouton', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Pressable(
              semanticLabel: 'Payer',
              child: SizedBox(width: 60, height: 44),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Payer').first),
      matchesSemantics(
        label: 'Payer',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        isFocusable: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('la zone tactile atteint 44 pt sans grossir le dessin', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: Pressable(
            hitSlop: 7,
            onTap: () {},
            child: const SizedBox(width: 30, height: 30),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(Pressable)), const Size(44, 44));
  });
}
