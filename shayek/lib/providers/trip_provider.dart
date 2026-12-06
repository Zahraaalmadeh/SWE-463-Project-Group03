import 'dart:math';

import 'package:flutter/foundation.dart';

import '../database/trip_repository.dart';
import '../models/trip.dart';
import '../validation/trip_validator.dart';

/// Owns trip records and coordinates trip CRUD with persistence.
class TripProvider extends ChangeNotifier {
  TripProvider({TripRepository? repository})
    : _repository = repository ?? SqfliteTripRepository();

  final TripRepository _repository;
  final List<Trip> _trips = [];
  final _random = Random();
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  List<Trip> get trips => List.unmodifiable(_trips);
  bool get isLoading => _isLoading;

  /// Why the last [loadTrips] failed, or null. Home shows this in place of
  /// the trip list, so only load failures set it; [createTrip] reports save
  /// failures to its caller by throwing instead.
  String? get errorMessage => _errorMessage;

  /// Returns the loaded trip with [id], or null when it is not in memory.
  Trip? tripById(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  /// Loads every trip from the local database, soonest departure first.
  /// Screens call this once (e.g. from initState) and otherwise only read
  /// `trips`/`isLoading`/`errorMessage` through this provider, never through
  /// DatabaseService directly. Pass [refresh] to load again after a failure
  /// (Home's "Try again" button).
  Future<void> loadTrips({bool refresh = false}) async {
    if ((_hasLoaded && !refresh) || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final saved = await _repository.getTrips();
      _trips
        ..clear()
        ..addAll(saved)
        ..sort((a, b) => a.departureDate.compareTo(b.departureDate));
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = 'Could not load trips. Please try again.';
      debugPrint('Failed to load trips: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves a new trip and adds it to [trips], so listeners such as Home show
  /// it immediately.
  ///
  /// Throws if the input is invalid or the trip could not be saved; in that
  /// case [trips] and [errorMessage] are left unchanged.
  Future<Trip> createTrip({
    required String name,
    required TripType type,
    required int durationDays,
    required DateTime departureDate,
    required int travelerCount,
    String? listId,
  }) async {
    final nameError = TripValidator.validateName(name);
    if (nameError != null) {
      throw ArgumentError.value(name, 'name', nameError);
    }
    final durationError = TripValidator.validateDuration(durationDays);
    if (durationError != null) {
      throw RangeError.value(durationDays, 'durationDays', durationError);
    }
    final travelersError = TripValidator.validateTravelerCount(travelerCount);
    if (travelersError != null) {
      throw RangeError.value(travelerCount, 'travelerCount', travelersError);
    }

    final trip = Trip(
      id: _newId(),
      name: name.trim(),
      type: type,
      durationDays: durationDays,
      departureDate: TripValidator.dateOnly(departureDate),
      travelerCount: travelerCount,
      listId: listId,
    );

    await _repository.insertTrip(trip);

    _trips
      ..add(trip)
      ..sort((a, b) => a.departureDate.compareTo(b.departureDate));
    notifyListeners();
    return trip;
  }

  Future<void> updateReminder({
    required String tripId,
    required bool enabled,
    required DateTime? reminderTime,
  }) async {
    final trip = tripById(tripId);
    if (trip == null) return;
    final updated = Trip(
      id: trip.id,
      name: trip.name,
      type: trip.type,
      durationDays: trip.durationDays,
      departureDate: trip.departureDate,
      travelerCount: trip.travelerCount,
      listId: trip.listId,
      reminderEnabled: enabled,
      reminderTime: enabled ? reminderTime : null,
    );
    await _repository.updateTrip(updated);
    final index = _trips.indexWhere((item) => item.id == tripId);
    if (index >= 0) {
      _trips[index] = updated;
      notifyListeners();
    }
  }

  Future<void> attachList(Trip trip, String listId) async {
    await _repository.attachList(trip.id, listId);
    final index = _trips.indexWhere((item) => item.id == trip.id);
    if (index >= 0) {
      _trips[index] = Trip(
        id: trip.id,
        name: trip.name,
        type: trip.type,
        durationDays: trip.durationDays,
        departureDate: trip.departureDate,
        travelerCount: trip.travelerCount,
        listId: listId,
        reminderEnabled: trip.reminderEnabled,
        reminderTime: trip.reminderTime,
      );
      notifyListeners();
    }
  }

  /// Deletes [trip] from the database and from [trips]. Throws if the delete
  /// fails, leaving [trips] unchanged.
  Future<void> deleteTrip(Trip trip) async {
    await _repository.deleteTrip(trip.id);
    _trips.removeWhere((item) => item.id == trip.id);
    notifyListeners();
  }

  String _newId() {
    final suffix = _random
        .nextInt(0x7fffffff)
        .toRadixString(16)
        .padLeft(8, '0');
    return 'trip-${DateTime.now().microsecondsSinceEpoch}-$suffix';
  }
}
