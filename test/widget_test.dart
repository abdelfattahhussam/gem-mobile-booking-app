import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/main.dart';

void main() {
  testWidgets('App renders test page with Booking and Paymob checkout button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(googleInitError: 'test_mode'));
    await tester.pump();

    // Verify main diagnostic titles and booking action button
    expect(find.text('GEM Setup Test'), findsOneWidget);
    expect(find.text('GEM Firebase Setup Test'), findsOneWidget);
    expect(find.text('Book Tickets & Paymob Checkout'), findsOneWidget);
  });
}
