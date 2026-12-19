import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projectexam/main.dart';

Future<void> openLogin(WidgetTester tester) async {
  await tester.pumpWidget(const TicketBookingApp());
  await tester.tap(find.text('Get Started'));
  await tester.pumpAndSettle();
}

Future<void> openHome(WidgetTester tester) async {
  await openLogin(tester);
  await tester.enterText(find.byType(TextFormField).at(0), 'muna@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'secure123');
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows high contrast login and correct social controls', (
    tester,
  ) async {
    await openLogin(tester);

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNWidgets(2));
  });

  testWidgets('login validates fields and opens home for valid input', (
    tester,
  ) async {
    await openLogin(tester);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'muna@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secure123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Where do you want to go?'), findsOneWidget);
  });

  testWidgets('register rejects mismatched passwords and accepts valid input', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Muna Ali');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'muna@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'secure123');
    await tester.enterText(find.byType(TextFormField).at(3), 'different123');
    await tester.ensureVisible(find.text('Register').last);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(3), 'secure123');
    await tester.ensureVisible(find.text('Register').last);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Where do you want to go?'), findsOneWidget);
  });

  testWidgets('category selection and bottom tabs preserve home state', (
    tester,
  ) async {
    await openHome(tester);

    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.text('Search trains...'), findsOneWidget);
    expect(find.text('Search Trains'), findsOneWidget);

    await tester.tap(find.text('My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('No upcoming bookings'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Search trains...'), findsOneWidget);
    expect(find.text('Search Trains'), findsOneWidget);
  });

  testWidgets('destination booking appears in tickets and profile count', (
    tester,
  ) async {
    await openHome(tester);

    await tester.tap(find.text('Dubai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book Now'));
    await tester.pumpAndSettle();
    expect(find.text('Dubai ticket added to My Tickets.'), findsOneWidget);

    await tester.tap(find.text('My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Dubai'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('1 bookings'), findsOneWidget);
  });

  testWidgets('search filters results and confirmed ticket returns to home', (
    tester,
  ) async {
    await openHome(tester);
    await tester.enterText(find.byType(TextField), 'Istanbul');
    await tester.tap(find.text('Search Flights'));
    await tester.pumpAndSettle();

    expect(find.text('Flight Results'), findsOneWidget);
    expect(find.text('Istanbul'), findsOneWidget);
    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();
    expect(find.text('Booking Confirmed!'), findsOneWidget);
    await tester.ensureVisible(find.text('Back to Home'));
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('Where do you want to go?'), findsOneWidget);

    await tester.tap(find.text('My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Istanbul'), findsOneWidget);
  });
}
