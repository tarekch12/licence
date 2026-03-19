import 'package:flutter_test/flutter_test.dart';
import 'package:licence/app/job_connect_app.dart';

void main() {
  testWidgets('job connect routes from auth choice to poster profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const JobConnectApp());

    expect(find.text('Choose how the user enters the app'), findsOneWidget);

    await tester.tap(find.text('Open sign up'));
    await tester.pumpAndSettle();

    expect(find.text('Account registration'), findsOneWidget);

    await tester.tap(find.text('Create account and select type'));
    await tester.pumpAndSettle();

    expect(find.text('Select Type'), findsOneWidget);

    await tester.tap(find.text('Poster'));
    await tester.pumpAndSettle();

    expect(find.text('Complete poster profile'), findsOneWidget);
    expect(find.text('Publish poster profile'), findsOneWidget);
  });
}
