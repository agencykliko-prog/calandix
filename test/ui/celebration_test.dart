import 'package:eventa/core/auth/profile.dart';
import 'package:eventa/core/auth/session_provider.dart';
import 'package:eventa/features/events/presentation/events_providers.dart';
import 'package:eventa/ui/motion/celebration.dart';
import 'package:eventa/ui/motion/count_up.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cocher une tâche ne lance ni confettis ni son', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).signIn(UserRole.organizer);
    final e = (await c.read(eventsProvider.future)).first;
    final t = e.tasks.firstWhere((x) => !x.done);
    c.read(eventsProvider.notifier).toggleTask(e.id, t.id);
    expect(c.read(celebrationProvider), isNull);
  });

  testWidgets('les confettis s’affichent puis disparaissent sans erreur', (
    tester,
  ) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: CelebrationHost(child: Scaffold(body: Text('fête'))),
        ),
      ),
    );
    for (final b in Burst.values) {
      c.read(celebrationProvider.notifier).fire(b);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    // Toutes les gerbes finissent : plus rien ne tourne après 3 s.
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('le montant défile jusqu’à sa valeur', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CountUp(value: 1250, format: (v) => '$v FCFA')),
    );
    expect(find.text('0 FCFA'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1250 FCFA'), findsOneWidget);
  });
}
