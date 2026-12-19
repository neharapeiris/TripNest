import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String trips = 'trips';
  static const String expenses = 'expenses';
  static const String packing = 'packing';
  static const String journal = 'journal';

  static String _activeUserId = 'local';
  static const String _pendingKeyPrefix = 'tripnest_pending_operations_';
  static const String _collectionPrefix = 'tripnest_collection_';
  static Future<void> Function()? syncPending;

  static const Set<String> _dateFields = {
    'startDate',
    'endDate',
    'date',
    'createdAt',
    'updatedAt',
  };

  static String _collectionKey(String collection) =>
      '$_collectionPrefix${_activeUserId}_$collection';

  static String get _pendingKey => '$_pendingKeyPrefix$_activeUserId';

  static String get _budgetKey => 'tripnest_budget_$_activeUserId';

  static Future<void> setUserId(String? userId) async {
    final preferences = await SharedPreferences.getInstance();
    final nextUserId = userId ?? 'local';

    // Preserve pre-auth local data by moving it to the first signed-in account.
    if (_activeUserId == 'local' && nextUserId != 'local') {
      for (final collection in [trips, expenses, packing, journal]) {
        final legacyKey = '$_collectionPrefix$collection';
        final userKey = '$_collectionPrefix${nextUserId}_$collection';
        final legacyValue = preferences.getString(legacyKey);
        if (legacyValue != null && !preferences.containsKey(userKey)) {
          await preferences.setString(userKey, legacyValue);
        }
        await preferences.remove(legacyKey);
      }
      final legacyBudget = preferences.getDouble('tripnest_budget');
      final userBudgetKey = 'tripnest_budget_$nextUserId';
      if (legacyBudget != null && !preferences.containsKey(userBudgetKey)) {
        await preferences.setDouble(userBudgetKey, legacyBudget);
      }
      await preferences.remove('tripnest_budget');

      final legacyPending = preferences.getString('tripnest_pending_operations');
      final userPendingKey = '$_pendingKeyPrefix$nextUserId';
      if (legacyPending != null && !preferences.containsKey(userPendingKey)) {
        await preferences.setString(userPendingKey, legacyPending);
      }
      await preferences.remove('tripnest_pending_operations');
    }

    _activeUserId = nextUserId;
  }

  static Future<bool> hasCollection(String collection) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.containsKey(_collectionKey(collection));
  }

  static Future<List<Map<String, dynamic>>> loadCollection(
    String collection,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final jsonString = preferences.getString(_collectionKey(collection));
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((entry) => _decodeMap(Map<String, dynamic>.from(entry)))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  /// Replaces only the local cache after a successful cloud read.
  static Future<void> replaceLocalCollection(
    String collection,
    List<Map<String, dynamic>> records,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _collectionKey(collection),
      jsonEncode(records, toEncodable: _encodeValue),
    );
  }

  /// Persists a whole local collection and records per-document writes for sync.
  ///
  /// Each item receives a stable ID the first time it is saved. The caller's
  /// maps are updated too so later edits and deletes keep the same ID.
  static Future<void> saveCollection(
    String collection,
    List<Map<String, dynamic>> records,
  ) async {
    final previousRecords = await loadCollection(collection);
    final preferences = await SharedPreferences.getInstance();
    final normalized = <Map<String, dynamic>>[];

    for (final record in records) {
      record.putIfAbsent(
        'id',
        () => DateTime.now().microsecondsSinceEpoch.toString(),
      );
      normalized.add(Map<String, dynamic>.from(record));
    }

    await preferences.setString(
      _collectionKey(collection),
      jsonEncode(normalized, toEncodable: _encodeValue),
    );

    final previousById = {
      for (final record in previousRecords) record['id'].toString(): record,
    };
    final currentById = {
      for (final record in normalized) record['id'].toString(): record,
    };

    for (final entry in currentById.entries) {
      final previous = previousById[entry.key];
      if (previous == null || !_sameRecord(previous, entry.value)) {
        await _enqueueOperation({
          'collection': collection,
          'documentId': entry.key,
          'action': 'upsert',
          'data': entry.value,
        });
      }
    }

    for (final documentId in previousById.keys) {
      if (!currentById.containsKey(documentId)) {
        await _enqueueOperation({
          'collection': collection,
          'documentId': documentId,
          'action': 'delete',
        });
      }
    }
    _requestSync();
  }

  static Future<double?> loadBudget() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble(_budgetKey);
  }

  static Future<void> replaceLocalBudget(double budget) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_budgetKey, budget);
  }

  static Future<void> saveBudget(double budget) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_budgetKey, budget);
    await _enqueueOperation({
      'collection': 'settings',
      'documentId': 'budget',
      'action': 'upsert',
      'data': {'id': 'budget', 'amount': budget},
    });
    _requestSync();
  }

  static Future<List<Map<String, dynamic>>> loadPendingOperations() async {
    final preferences = await SharedPreferences.getInstance();
    final jsonString = preferences.getString(_pendingKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  static void _requestSync() {
    if (_activeUserId != 'local' && syncPending != null) {
      unawaited(syncPending!.call());
    }
  }

  static Future<void> removePendingOperation(String operationId) async {
    final operations = await loadPendingOperations();
    operations.removeWhere((operation) => operation['operationId'] == operationId);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _pendingKey,
      jsonEncode(operations, toEncodable: _encodeValue),
    );
  }

  static Future<void> _enqueueOperation(Map<String, dynamic> operation) async {
    final operations = await loadPendingOperations();
    final operationId =
        '${operation['collection']}:${operation['documentId']}';

    // Keep only the newest operation for a document while offline.
    operations.removeWhere(
      (existing) =>
          existing['operationId'] == operationId ||
          (existing['collection'] == operation['collection'] &&
              existing['documentId'] == operation['documentId']),
    );
    operations.add({...operation, 'operationId': operationId});

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _pendingKey,
      jsonEncode(operations, toEncodable: _encodeValue),
    );
  }

  static bool _sameRecord(
    Map<String, dynamic> previous,
    Map<String, dynamic> current,
  ) {
    return jsonEncode(previous, toEncodable: _encodeValue) ==
        jsonEncode(current, toEncodable: _encodeValue);
  }

  static Object? _encodeValue(Object? value) {
    if (value is DateTime) return value.toIso8601String();
    return value;
  }

  static Map<String, dynamic> _decodeMap(Map<String, dynamic> value) {
    return value.map((key, item) {
      if (_dateFields.contains(key) && item is String) {
        return MapEntry(key, DateTime.tryParse(item) ?? item);
      }
      if (item is Map) {
        return MapEntry(key, _decodeMap(Map<String, dynamic>.from(item)));
      }
      if (item is List) {
        return MapEntry(
          key,
          item
              .map(
                (nested) => nested is Map
                    ? _decodeMap(Map<String, dynamic>.from(nested))
                    : nested,
              )
              .toList(),
        );
      }
      return MapEntry(key, item);
    });
  }
}
