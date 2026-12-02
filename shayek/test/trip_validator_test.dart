import 'package:flutter_test/flutter_test.dart';
import 'package:shayek/validation/trip_validator.dart';

void main() {
  final today = DateTime(2026, 12, 2, 18, 45);

  group('validateName', () {
    test('accepts a normal name', () {
      expect(TripValidator.validateName('Summer in Santorini'), isNull);
    });

    test('rejects empty and whitespace-only names', () {
      expect(TripValidator.validateName(''), 'Please enter a trip name.');
      expect(TripValidator.validateName('   '), 'Please enter a trip name.');
    });

    test('measures length after trimming', () {
      final atLimit = 'a' * TripValidator.maxNameLength;
      expect(TripValidator.validateName('  $atLimit  '), isNull);
      expect(TripValidator.validateName('${atLimit}a'), isNotNull);
    });
  });

  group('validateDepartureDate', () {
    test('requires a date', () {
      expect(
        TripValidator.validateDepartureDate(null, today: today),
        'Please choose a departure date.',
      );
    });

    test('accepts today regardless of the time of day', () {
      expect(
        TripValidator.validateDepartureDate(
          DateTime(2026, 12, 2),
          today: today,
        ),
        isNull,
      );
    });

    test('rejects past dates', () {
      expect(
        TripValidator.validateDepartureDate(
          DateTime(2026, 12, 1, 23, 59),
          today: today,
        ),
        'Departure date cannot be in the past.',
      );
    });
  });

  group('counters', () {
    test('duration must be within the allowed range', () {
      expect(
        TripValidator.validateDuration(TripValidator.minDurationDays),
        isNull,
      );
      expect(
        TripValidator.validateDuration(TripValidator.maxDurationDays),
        isNull,
      );
      expect(TripValidator.validateDuration(0), isNotNull);
      expect(
        TripValidator.validateDuration(TripValidator.maxDurationDays + 1),
        isNotNull,
      );
    });

    test('traveler count must be within the allowed range', () {
      expect(
        TripValidator.validateTravelerCount(TripValidator.minTravelers),
        isNull,
      );
      expect(
        TripValidator.validateTravelerCount(TripValidator.maxTravelers),
        isNull,
      );
      expect(TripValidator.validateTravelerCount(0), isNotNull);
      expect(
        TripValidator.validateTravelerCount(TripValidator.maxTravelers + 1),
        isNotNull,
      );
    });
  });

  test('dateOnly drops the time of day', () {
    expect(TripValidator.dateOnly(today), DateTime(2026, 12, 2));
  });
}
