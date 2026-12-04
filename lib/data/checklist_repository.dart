import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/checklist.dart';

/// Thrown when the storage layer cannot read or write.
class StorageException implements Exception {
  final String message;
  StorageException(this.message);
  @override
  String toString() => message;
}

/// Storage contract so the UI never talks to SharedPreferences directly.
abstract class ChecklistRepository {
  Future<List<Checklist>> loadAll();
  Future<void> saveAll(List<Checklist> lists);
}

/// Local-storage implementation (SharedPreferences, JSON string).
/// [simulateFailure] lets Test 4 reproduce an unavailable storage/service on demand.
class LocalChecklistRepository implements ChecklistRepository {
  static const _key = 'listminute.lists.v1';
  static const Duration _latency = Duration(milliseconds: 600); // visible loading feedback
  bool simulateFailure = false;

  @override
  Future<List<Checklist>> loadAll() async {
    await Future.delayed(_latency);
    if (simulateFailure) throw StorageException('Could not load your checklists. Storage is unavailable.');
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return _sampleData();
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Checklist.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } on FormatException {
      throw StorageException('Saved data is damaged and could not be read.');
    }
  }

  @override
  Future<void> saveAll(List<Checklist> lists) async {
    await Future.delayed(_latency);
    if (simulateFailure) throw StorageException('Could not save. Storage is unavailable – your changes were not lost, tap Retry.');
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_key, jsonEncode(lists.map((e) => e.toJson()).toList()));
    if (!ok) throw StorageException('Could not save. Please try again.');
  }

  /// Sample data (original, not copied from any app).
  List<Checklist> _sampleData() => [
        Checklist(
          id: 's1',
          title: 'MOVDEV Final Review',
          subject: 'Mobile Development',
          updatedAt: DateTime.now(),
          items: const [
            ChecklistItem(id: 's1a', text: 'Review navigation diagram', done: true),
            ChecklistItem(id: 's1b', text: 'Practise state management'),
            ChecklistItem(id: 's1c', text: 'Run the five test scenarios'),
          ],
        ),
      ];
}
