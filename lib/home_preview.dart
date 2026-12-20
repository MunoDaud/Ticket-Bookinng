import 'package:flutter/material.dart';

import 'main.dart';
import 'models/ticket.dart';
import 'services/auth_service.dart';
import 'services/booking_store.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      home: HomeScreen(
        user: const AppUser(
          uid: 'preview-user',
          email: 'preview@example.com',
          displayName: 'Muna',
        ),
        authService: _PreviewAuthService(),
        store: _PreviewBookingStore(),
      ),
    ),
  );
}

class _PreviewAuthService implements AuthService {
  @override
  AppUser? get currentUser => const AppUser(
    uid: 'preview-user',
    email: 'preview@example.com',
    displayName: 'Muna',
  );

  @override
  Stream<AppUser?> get authStateChanges => Stream.value(currentUser);

  @override
  Future<AppUser> createUserWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async => AppUser(uid: 'preview-user', email: email, displayName: name);

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => currentUser!;

  @override
  Future<void> signOut() async {}
}

class _PreviewBookingStore implements BookingStore {
  @override
  Stream<List<Ticket>> watchTickets(String uid) => Stream.value(const []);

  @override
  Future<Ticket> addTicket({
    required String uid,
    required String destination,
    required TransportCategory category,
    required String price,
    DateTime? travelDate,
  }) async => Ticket(
    reference: '#PREVIEW',
    destination: destination,
    category: category,
    price: price,
    travelDate: travelDate ?? DateTime.now(),
  );
}
