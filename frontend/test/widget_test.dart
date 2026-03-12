import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doctor_appointment_booking/main.dart';

void main() {
  testWidgets('App launches to Splash then Login', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const DoctorApp());

    // Initial route is Splash.
    expect(find.text('Doctor Booking'), findsOneWidget);

    // Splash auto-navigates after 2 seconds to Login.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
