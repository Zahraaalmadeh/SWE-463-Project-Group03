import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/checklist_provider.dart';
import '../providers/trip_provider.dart';

/// Asks before deleting [trip], then deletes it with its checklist and family
/// members. Returns true when the trip was deleted.
Future<bool> confirmAndDeleteTrip(BuildContext context, Trip trip) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete trip?'),
      content: Text(
        '“${trip.name}” and its packing checklist and family members will be '
        'deleted. This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  final checklist = context.read<ChecklistProvider>();
  try {
    await context.read<TripProvider>().deleteTrip(trip);
  } catch (error) {
    debugPrint('Failed to delete trip: $error');
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Could not delete the trip. Please try again.'),
      ),
    );
    return false;
  }
  checklist.forgetTrip(trip.id);
  messenger.showSnackBar(
    SnackBar(content: Text('“${trip.name}” was deleted.')),
  );
  return true;
}
