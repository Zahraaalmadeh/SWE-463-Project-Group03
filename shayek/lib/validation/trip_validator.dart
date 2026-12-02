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
  static const maxNameLength = 60;

  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Please enter a trip name.';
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
