import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tripnest/core/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves records locally and restores date fields as DateTime', () async {
    final startDate = DateTime(2027, 4, 12);
    final records = <Map<String, dynamic>>[
      {'title': 'Kyoto', 'startDate': startDate},
    ];

    await StorageService.saveCollection(StorageService.trips, records);
    final restored = await StorageService.loadCollection(StorageService.trips);

    expect(restored, hasLength(1));
    expect(restored.single['title'], 'Kyoto');
    expect(restored.single['startDate'], startDate);
    expect(restored.single['id'], isNotEmpty);
  });

  test('keeps only the latest offline operation for a record', () async {
    final records = <Map<String, dynamic>>[
      {'id': 'trip-1', 'title': 'Kyoto'},
    ];

    await StorageService.saveCollection(StorageService.trips, records);
    records.single['title'] = 'Kyoto and Osaka';
    await StorageService.saveCollection(StorageService.trips, records);

    var pending = await StorageService.loadPendingOperations();
    expect(pending, hasLength(1));
    expect(pending.single['action'], 'upsert');
    expect(pending.single['data']['title'], 'Kyoto and Osaka');

    await StorageService.saveCollection(StorageService.trips, []);
    pending = await StorageService.loadPendingOperations();
    expect(pending, hasLength(1));
    expect(pending.single['action'], 'delete');
    expect(pending.single['documentId'], 'trip-1');
  });

  test('persists budget locally and queues it for synchronization', () async {
    await StorageService.saveBudget(85000);

    expect(await StorageService.loadBudget(), 85000);
    final pending = await StorageService.loadPendingOperations();
    expect(pending, hasLength(1));
    expect(pending.single['collection'], 'settings');
    expect(pending.single['data']['amount'], 85000);
  });

  test('migrates old local data and isolates each signed-in user', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'tripnest_collection_trips',
      '[{"id":"old-trip","title":"Saved locally"}]',
    );

    await StorageService.setUserId('user-a');
    expect(
      (await StorageService.loadCollection(StorageService.trips)).single['title'],
      'Saved locally',
    );

    await StorageService.saveCollection(StorageService.trips, [
      {'id': 'user-a-trip', 'title': 'A private trip'},
    ]);
    await StorageService.setUserId('user-b');
    expect(await StorageService.loadCollection(StorageService.trips), isEmpty);

    await StorageService.setUserId('user-a');
    expect(
      (await StorageService.loadCollection(StorageService.trips)).single['title'],
      'A private trip',
    );
    await StorageService.setUserId(null);
  });
}
