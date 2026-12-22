import 'package:flutter_test/flutter_test.dart';
import 'package:reverse_way_guess/app.dart';
import 'package:reverse_way_guess/app_scope.dart';
import 'package:reverse_way_guess/data/dictionary.dart';

void main() {
  testWidgets('home screen shows the offline game actions', (tester) async {
    final controller = AppController(
      dictionary: Dictionary(
        words: {'garden', 'table', 'planet'},
        common: ['garden', 'table', 'planet'],
      ),
    );
    controller.screen = AppScreen.home;
    await tester.pumpWidget(ReverseWayApp(controller: controller));
    expect(find.text('Pass and Play'), findsOneWidget);
    expect(find.text('Solo'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
  });
}
