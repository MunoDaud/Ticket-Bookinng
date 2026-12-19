import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum TransportCategory { flights, train, buses, cars }

extension TransportCategoryLabels on TransportCategory {
  String get label => switch (this) {
    TransportCategory.flights => 'Flights',
    TransportCategory.train => 'Train',
    TransportCategory.buses => 'Buses',
    TransportCategory.cars => 'Cars',
  };

  String get searchHint => switch (this) {
    TransportCategory.flights => 'Search flights...',
    TransportCategory.train => 'Search trains...',
    TransportCategory.buses => 'Search buses...',
    TransportCategory.cars => 'Search cars...',
  };

  String get actionLabel => switch (this) {
    TransportCategory.flights => 'Search Flights',
    TransportCategory.train => 'Search Trains',
    TransportCategory.buses => 'Search Buses',
    TransportCategory.cars => 'Search Cars',
  };

  String get resultsLabel => switch (this) {
    TransportCategory.flights => 'Flight Results',
    TransportCategory.train => 'Train Results',
    TransportCategory.buses => 'Bus Results',
    TransportCategory.cars => 'Car Results',
  };

  IconData get icon => switch (this) {
    TransportCategory.flights => Icons.flight,
    TransportCategory.train => Icons.train,
    TransportCategory.buses => Icons.directions_bus,
    TransportCategory.cars => Icons.directions_car,
  };
}

class Ticket {
  final String reference;
  final String destination;
  final TransportCategory category;
  final String price;
  final DateTime travelDate;

  const Ticket({
    required this.reference,
    required this.destination,
    required this.category,
    required this.price,
    required this.travelDate,
  });

  factory Ticket.fromMap(Map<String, dynamic> data) {
    final categoryName = data['category'];
    final rawTravelDate = data['travelDate'];
    final travelDate = switch (rawTravelDate) {
      Timestamp value => value.toDate(),
      DateTime value => value,
      _ => throw const FormatException('Ticket has an invalid travel date.'),
    };

    return Ticket(
      reference: data['reference'] as String,
      destination: data['destination'] as String,
      category: TransportCategory.values.byName(categoryName as String),
      price: data['price'] as String,
      travelDate: travelDate,
    );
  }

  Map<String, Object> toMap() => {
    'reference': reference,
    'destination': destination,
    'category': category.name,
    'price': price,
    'travelDate': Timestamp.fromDate(travelDate),
  };
}
