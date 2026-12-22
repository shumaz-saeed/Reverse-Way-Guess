import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reverse_way_guess/app.dart';
import 'package:reverse_way_guess/app_scope.dart';
import 'package:reverse_way_guess/data/dictionary.dart';
import 'package:reverse_way_guess/game/match.dart';

void main() {
  testWidgets('a typed pass-and-play round can be finished', (tester) async {
    final controller = AppController(
      dictionary: Dictionary(
        words: {'garden', 'table', 'planet', 'castle'},
        common: ['garden', 'table', 'planet', 'castle'],
      ),
    );
    controller.screen = AppScreen.home;
    await tester.pumpWidget(ReverseWayApp(controller: controller));

    await tester.tap(find.text('Pass and Play'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Ada');
    await tester.enterText(find.byType(TextField).at(1), 'Bea');
    await tester.pump();
    await tester.tap(find.text('Start match'));
    await tester.pumpAndSettle();

    expect(find.text('Ada, set a word'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'garden');
    await tester.pump();
    await tester.tap(find.text('Lock word'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and hide'));
    await tester.pumpAndSettle();

    expect(find.text("I'm the other player"), findsOneWidget);
    expect(find.text('garden'), findsNothing);
    await tester.tap(find.text("I'm the other player"));
    await tester.pumpAndSettle();

    expect(find.text('Bea guesses'), findsOneWidget);
    expect(find.text('garden'), findsNothing);
    expect(find.text('nedrag'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'garden');
    await tester.pump();
    await tester.tap(find.text('Submit guess'));
    await tester.pumpAndSettle();

    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Original: garden'), findsOneWidget);
    expect(find.text('Reversed: nedrag'), findsOneWidget);
    expect(controller.match?.phase, MatchPhase.reveal);
    expect(controller.match?.scores, [0, 10]);
  });
}
