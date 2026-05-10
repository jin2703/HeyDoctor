import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hey_doctor/app.dart';

void main() {
  testWidgets('renders auth and search flow', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HeyDoctorApp()));

    expect(find.text('Hey Doctor'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue as guest'));
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Care categories'), findsOneWidget);
    expect(find.text('Symptoms'), findsOneWidget);
    expect(find.text('Find hospitals'), findsOneWidget);
  });
}
