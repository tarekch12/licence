import 'package:flutter_test/flutter_test.dart';
import 'package:khadamati/app/job_connect_app.dart';

void main() {
  testWidgets('sign up employer flow opens employer profile before app shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const JobConnectApp());

    expect(find.text('Sign in'), findsWidgets);

    await tester.tap(find.text('No account? Sign up'));
    await tester.pumpAndSettle();

    expect(find.text('Sign up'), findsWidgets);

    await tester.tap(find.text('Sign up').last);
    await tester.pumpAndSettle();

    expect(
      find.text('After this step, complete the profile information.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Employer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue to profile'));
    await tester.pumpAndSettle();

    expect(find.text('Employer profile'), findsOneWidget);
    expect(find.text('Save employer profile'), findsOneWidget);
  });
}
