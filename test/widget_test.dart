import 'package:flutter_test/flutter_test.dart';
import 'package:licence/main.dart';

void main() {
  testWidgets('job connect screen shows role-based onboarding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Job Connect'), findsOneWidget);
    expect(find.text('Build your access'), findsOneWidget);
    expect(find.text('Candidate registration'), findsOneWidget);

    await tester.tap(find.text('Poster'));
    await tester.pumpAndSettle();

    expect(find.text('Poster registration'), findsOneWidget);
    expect(find.text('Create poster account'), findsOneWidget);
  });
}
