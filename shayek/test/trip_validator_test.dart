import 'package:flutter_test/flutter_test.dart';
import 'package:shayek/models/trip.dart';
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

    test('rejects names without any letter or number', () {
      expect(
        TripValidator.validateName('!!! ...'),
        'Trip name must include letters or numbers.',
      );
    });

    test('accepts names in other scripts', () {
      expect(TripValidator.validateName('رحلة العائلة'), isNull);
    });

    test('rejects names shorter than the minimum', () {
      expect(
        TripValidator.validateName(' a '),
        'Trip name must be at least ${TripValidator.minNameLength} characters.',
      );
      expect(TripValidator.validateName('NY'), isNull);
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

  group('validateDepartureDate limit', () {
    test('accepts the last allowed day and rejects the day after', () {
      final last = TripValidator.latestDepartureDate(DateTime(2026, 12, 2));
      expect(last, DateTime(2031, 12, 2));
      expect(TripValidator.validateDepartureDate(last, today: today), isNull);
      expect(
        TripValidator.validateDepartureDate(
          last.add(const Duration(days: 1)),
          today: today,
        ),
        'Departure date must be within the next '
        '${TripValidator.maxYearsAhead} years.',
      );
    });
  });

  group('validateNotDuplicate', () {
    final existing = [
      Trip(
        id: 'trip-1',
        name: 'Summer in Santorini',
        type: TripType.beach,
        durationDays: 5,
        departureDate: DateTime(2026, 12, 20),
        travelerCount: 2,
      ),
    ];

    test('flags the same name on the same day, ignoring case', () {
      expect(
        TripValidator.validateNotDuplicate(
          name: '  summer IN santorini ',
          departureDate: DateTime(2026, 12, 20, 9),
          existingTrips: existing,
        ),
        'You already have a trip with this name on this date.',
      );
    });

    test('allows the same name on a different day', () {
      expect(
        TripValidator.validateNotDuplicate(
          name: 'Summer in Santorini',
          departureDate: DateTime(2027, 6, 20),
          existingTrips: existing,
        ),
        isNull,
      );
    });

    test('allows a different name on the same day', () {
      expect(
        TripValidator.validateNotDuplicate(
          name: 'Work trip',
          departureDate: DateTime(2026, 12, 20),
          existingTrips: existing,
        ),
        isNull,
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
