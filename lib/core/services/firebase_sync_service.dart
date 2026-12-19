import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'storage_service.dart';

class FirebaseSyncService {
  FirebaseSyncService._();

  static const String databaseId = 'tripnest';
  static bool _syncing = false;

  static FirebaseFirestore get _database => FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: databaseId,
  );

  static Future<void> syncPending(String userId) async {
    if (_syncing) return;
    _syncing = true;

    try {
      final operations = await StorageService.loadPendingOperations();
      for (final operation in operations) {
        final collection = operation['collection'] as String?;
        final documentId = operation['documentId'] as String?;
        final action = operation['action'] as String?;
        if (collection == null || documentId == null || action == null) {
          continue;
        }
        if (!const {'trips', 'expenses', 'packing', 'journal', 'settings'}
            .contains(collection)) {
          await StorageService.removePendingOperation(
            operation['operationId'] as String,
          );
          continue;
        }

        final document = _database
            .collection('users')
            .doc(userId)
            .collection(collection)
            .doc(documentId);

        try {
          if (action == 'delete') {
            await document.delete().timeout(const Duration(seconds: 12));
          } else if (action == 'upsert') {
            final rawData = operation['data'];
            if (rawData is! Map) continue;
            final data = Map<String, dynamic>.from(rawData);

            // Journal photos stay in the app's private local files directory.
            // Firestore rules accept only a Cloud Storage path here, so keep the
            // remote field null and retain the actual path in the local cache.
            if (collection == StorageService.journal) data['image'] = null;

            await document.set(data).timeout(const Duration(seconds: 12));
          }
          await StorageService.removePendingOperation(
            operation['operationId'] as String,
          );
        } catch (_) {
          // Keep this operation queued. A later app resume or write retries it.
          return;
        }
      }
    } catch (_) {
      // Local CRUD remains available when Firebase is unreachable.
    } finally {
      _syncing = false;
    }
  }

  static Future<bool> syncAndPull(String userId) async {
    await syncPending(userId);
    if ((await StorageService.loadPendingOperations()).isNotEmpty) return false;

    try {
      for (final collection in [
        StorageService.trips,
        StorageService.expenses,
        StorageService.packing,
        StorageService.journal,
      ]) {
        final snapshot = await _database
            .collection('users')
            .doc(userId)
            .collection(collection)
            .get()
            .timeout(const Duration(seconds: 12));
        final records = snapshot.docs
            .map((document) => <String, dynamic>{
                  ...document.data(),
                  'id': document.id,
                })
            .toList();

        if (collection == StorageService.journal) {
          final localById = {
            for (final record in await StorageService.loadCollection(collection))
              record['id'].toString(): record,
          };
          for (final record in records) {
            final localImage = localById[record['id']]?['image'];
            // Preserve a device-local image path when refreshing cloud text.
            // Old Storage paths cannot be resolved on the Spark-plan app.
            record['image'] = localImage is String &&
                    localImage.isNotEmpty &&
                    !localImage.startsWith('users/') &&
                    !localImage.startsWith('http://') &&
                    !localImage.startsWith('https://')
                ? localImage
                : null;
          }
        }

        final hasLocalCache = await StorageService.hasCollection(collection);
        if (records.isNotEmpty || hasLocalCache) {
          await StorageService.replaceLocalCollection(collection, records);
        }
      }

      final budget = await _database
          .collection('users')
          .doc(userId)
          .collection('settings')
          .doc('budget')
          .get()
          .timeout(const Duration(seconds: 12));
      if (budget.exists) {
        await StorageService.replaceLocalBudget(
          (budget.data()?['amount'] as num).toDouble(),
        );
      }
      return true;
    } catch (_) {
      // Keep the cached collections when the device is offline or rules reject
      // access. The queued local changes remain available for the next retry.
      return false;
    }
  }
}
