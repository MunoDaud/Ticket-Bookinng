import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projectexam/models/ticket.dart';
import 'package:projectexam/main.dart';
import 'package:projectexam/services/auth_service.dart';
import 'package:projectexam/services/booking_store.dart';

class _FakeAuthService implements AuthService {
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast(sync: true);
  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _currentUser = AppUser(uid: 'test-user', email: email, displayName: 'Muna');
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> createUserWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    _currentUser = AppUser(uid: 'test-user', email: email, displayName: name);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}

class _FakeBookingStore implements BookingStore {
  final Map<String, List<Ticket>> _tickets = {};
  final Map<String, StreamController<List<Ticket>>> _controllers = {};

  @override
  Stream<List<Ticket>> watchTickets(String uid) async* {
    yield List.unmodifiable(_tickets[uid] ?? []);
    yield* _controllers
        .putIfAbsent(
          uid,
          () => StreamController<List<Ticket>>.broadcast(sync: true),
        )
        .stream;
  }

  @override
  Future<Ticket> addTicket({
    required String uid,
    required String destination,
    required TransportCategory category,
    required String price,
    DateTime? travelDate,
  }) async {
    final userTickets = _tickets.putIfAbsent(uid, () => []);
    final ticket = Ticket(
      reference: '#TK${userTickets.length + 1}',
      destination: destination,
      category: category,
      price: price,
      travelDate: travelDate ?? DateTime.now().add(const Duration(days: 7)),
    );
    userTickets.add(ticket);
    _controllers[uid]?.add(List.unmodifiable(userTickets));
    return ticket;
  }
}

Future<void> openLogin(WidgetTester tester) async {
  await tester.pumpWidget(
    TicketBookingApp(
      authService: _FakeAuthService(),
      bookingStore: _FakeBookingStore(),
    ),
  );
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
  testWidgets('home design shows the airplane and destination photos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        ),
        home: HomeScreen(
          user: const AppUser(
            uid: 'preview-user',
            email: 'preview@example.com',
            displayName: 'Muna',
          ),
          authService: _FakeAuthService(),
          store: _FakeBookingStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.image(const AssetImage('assets/images/welcome_airplane.jpg')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/destination_dubai.jpg')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/destination_istanbul.jpg')),
      findsOneWidget,
    );
    expect(find.text('Ticket Booking'), findsOneWidget);
    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('goldens/home_screen.png'),
    );
  });

  testWidgets('welcome page displays the supplied airplane image', (
    tester,
  ) async {
    await tester.pumpWidget(
      TicketBookingApp(
        authService: _FakeAuthService(),
        bookingStore: _FakeBookingStore(),
      ),
    );

    expect(
      find.image(const AssetImage('assets/images/welcome_airplane.jpg')),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
  });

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

  testWidgets('category buttons open their travel search pages', (
    tester,
  ) async {
    await openHome(tester);

    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.text('Train Tickets'), findsOneWidget);
    expect(find.text('Search Trains'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buses'));
    await tester.pumpAndSettle();
    expect(find.text('Bus Tickets'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cars'));
    await tester.pumpAndSettle();
    expect(find.text('Car Rentals'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('No upcoming bookings'), findsOneWidget);
    await tester.tap(find.text('Find a trip'));
    await tester.pumpAndSettle();
    expect(find.text('Where do you want to go?'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Where do you want to go?'), findsOneWidget);
  });

  testWidgets('train search validates, swaps locations, and opens results', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search Trains'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a destination location'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'Hargeisa');
    await tester.tap(find.byTooltip('Swap locations'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(0))
          .controller!
          .text,
      'Hargeisa',
    );
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(1))
          .controller!
          .text,
      'Mogadishu',
    );
    await tester.tap(find.byTooltip('Swap locations'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Departure Date'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search Trains'));
    await tester.pumpAndSettle();
    expect(find.text('Train Results'), findsOneWidget);
    expect(find.text('Mogadishu'), findsOneWidget);
    expect(find.text('Hargeisa'), findsWidgets);
  });

  testWidgets('car rental search shows vehicles and books the chosen route', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(find.text('Cars'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Hargeisa');
    await tester.tap(find.text('Search Cars'));
    await tester.pumpAndSettle();

    expect(find.text('Car Results'), findsOneWidget);
    expect(find.text('Toyota Corolla'), findsOneWidget);
    expect(find.text('\$40/day'), findsOneWidget);

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();
    expect(find.text('Booking Confirmed!'), findsOneWidget);
    expect(find.textContaining('Hargeisa'), findsOneWidget);
    await tester.ensureVisible(find.text('View My Tickets'));
    await tester.tap(find.text('View My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Hargeisa'), findsOneWidget);
    expect(find.text('Car Results'), findsNothing);
  });

  testWidgets('same-day bookings appear under upcoming tickets', (
    tester,
  ) async {
    final store = _FakeBookingStore();
    await store.addTicket(
      uid: 'ticket-user',
      destination: 'Hargeisa',
      category: TransportCategory.train,
      price: '\$15',
      travelDate: DateUtils.dateOnly(DateTime.now()),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MyTicketsScreen(
          user: AppUser(
            uid: 'ticket-user',
            email: 'muna@example.com',
            displayName: 'Muna',
          ),
          store: store,
          onBrowse: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hargeisa'), findsOneWidget);
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('No past bookings yet'), findsOneWidget);
  });

  testWidgets('destination list booking is saved and visible in My Tickets', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(find.text('See All  →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();
    expect(find.text('Dubai ticket added to My Tickets.'), findsOneWidget);

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.text('Dubai'), findsOneWidget);
    expect(find.textContaining('#TK1'), findsOneWidget);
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

    expect(find.text('Flight Tickets'), findsOneWidget);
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

  testWidgets('sign out returns the user to the welcome screen', (
    tester,
  ) async {
    await openHome(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
  });
}
