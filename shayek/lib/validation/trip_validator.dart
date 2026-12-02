import '../models/trip.dart';

/// The rules a new trip must satisfy, shared by the Create Trip form (which
/// shows the messages inline) and [TripProvider] (which refuses to save input
/// that bypassed the form).
///
/// Every `validate*` method returns a user-facing message, or null when the
/// value is valid.
abstract final class TripValidator {
  static const minDurationDays = 1;
  static const maxDurationDays = 90;
  static const minTravelers = 1;
  static const maxTravelers = 20;
  static const minNameLength = 2;
  static const maxNameLength = 60;

  /// How far ahead a departure may be planned; also the date picker's limit.
  static const maxYearsAhead = 5;

  // Any letter or digit in any script, so Arabic names are accepted too.
  static final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Please enter a trip name.';
    if (!_letterOrDigit.hasMatch(trimmed)) {
      return 'Trip name must include letters or numbers.';
    }
    if (trimmed.length < minNameLength) {
      return 'Trip name must be at least $minNameLength characters.';
    }
    if (trimmed.length > maxNameLength) {
      return 'Trip name must be $maxNameLength characters or fewer.';
    }
    return null;
  }

  /// [today] is injectable so tests do not depend on the real clock.
  static String? validateDepartureDate(DateTime? date, {DateTime? today}) {
    if (date == null) return 'Please choose a departure date.';
    final start = dateOnly(today ?? DateTime.now());
    if (dateOnly(date).isBefore(start)) {
      return 'Departure date cannot be in the past.';
    }
    if (dateOnly(date).isAfter(latestDepartureDate(start))) {
      return 'Departure date must be within the next $maxYearsAhead years.';
    }
    return null;
  }

  /// The last departure date allowed when planning on [today].
  static DateTime latestDepartureDate(DateTime today) =>
      DateTime(today.year + maxYearsAhead, today.month, today.day);

  /// Rejects a trip that repeats the name (ignoring case and surrounding
  /// spaces) of an existing trip leaving on the same day, which is almost
  /// always an accidental double entry.
  static String? validateNotDuplicate({
    required String name,
    required DateTime departureDate,
    required Iterable<Trip> existingTrips,
  }) {
    final key = name.trim().toLowerCase();
    final day = dateOnly(departureDate);
    for (final trip in existingTrips) {
      if (trip.name.trim().toLowerCase() == key &&
          dateOnly(trip.departureDate) == day) {
        return 'You already have a trip with this name on this date.';
      }
    }
    return null;
  }

  static String? validateDuration(int days) {
    if (days < minDurationDays || days > maxDurationDays) {
      return 'Duration must be between $minDurationDays and '
          '$maxDurationDays days.';
    }
    return null;
  }

  static String? validateTravelerCount(int count) {
    if (count < minTravelers || count > maxTravelers) {
      return 'Travelers must be between $minTravelers and $maxTravelers.';
    }
    return null;
  }

  /// Strips the time of day so dates compare by calendar day only.
  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
