import 'package:flutter_test/flutter_test.dart';
import 'package:licence/app/job_connect_app.dart';

void main() {
  testWidgets('job connect routes from auth choice to poster profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const JobConnectApp());

    expect(find.text('Sign in'), findsWidgets);

    await tester.tap(find.text('No account? Sign up'));
    await tester.pumpAndSettle();

    expect(find.text('Sign up'), findsWidgets);

    await tester.tap(find.text('Sign up').last);
    await tester.pumpAndSettle();

    expect(find.text('Select the account role.'), findsOneWidget);

    await tester.tap(find.text('Poster'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Poster profile'), findsOneWidget);
    expect(find.text('Publish profile'), findsOneWidget);
  });
}
