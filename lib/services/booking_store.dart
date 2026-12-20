import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ticket.dart';

abstract interface class BookingStore {
  Stream<List<Ticket>> watchTickets(String uid);

  Future<Ticket> addTicket({
    required String uid,
    required String destination,
    required TransportCategory category,
    required String price,
    DateTime? travelDate,
  });
}

class FirestoreBookingStore implements BookingStore {
  final FirebaseFirestore _firestore;

  FirestoreBookingStore({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _ticketsFor(String uid) =>
      _firestore.collection('users').doc(uid).collection('tickets');

  @override
  Stream<List<Ticket>> watchTickets(String uid) =>
      _ticketsFor(uid)
          .orderBy('travelDate')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((document) => Ticket.fromMap(document.data()))
                .toList(growable: false),
          );

  @override
  Future<Ticket> addTicket({
    required String uid,
    required String destination,
    required TransportCategory category,
    required String price,
    DateTime? travelDate,
  }) async {
    final document = _ticketsFor(uid).doc();
    final ticket = Ticket(
      reference: '#TK${document.id.substring(0, 8).toUpperCase()}',
      destination: destination,
      category: category,
      price: price,
      travelDate: travelDate ?? DateTime.now().add(const Duration(days: 7)),
    );
    await document.set(ticket.toMap());
    return ticket;
  }
}
