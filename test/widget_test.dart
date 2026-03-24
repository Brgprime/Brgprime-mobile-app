import 'package:flutter_test/flutter_test.dart';
import 'package:brg_prime/main.dart';

void main() {
  testWidgets('App should render without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const BRGPrimeApp(hasCompletedOnboarding: true));
    await tester.pumpAndSettle();

    // Verify the app renders the login screen
    expect(find.text('Welcome Back!'), findsOneWidget);
  });
}
