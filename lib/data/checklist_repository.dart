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

/// Local-storage implementation (SharedPreferences, JSON string, on the phone only).
/// [simulateFailure] lets Test 4 reproduce an unavailable storage on demand.
class LocalChecklistRepository implements ChecklistRepository {
  static const _key = 'listminute.checks.v2';
  static const Duration _latency = Duration(milliseconds: 600); // visible loading feedback
  bool simulateFailure = false;

  @override
  Future<List<Checklist>> loadAll() async {
    await Future.delayed(_latency);
    if (simulateFailure) throw StorageException('Could not load your checks. Storage is unavailable.');
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return sampleData();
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
  static List<Checklist> sampleData() {
    ChecklistItem it(String id, String t, {bool must = true, Phase p = Phase.leave}) =>
        ChecklistItem(id: id, text: t, mustHave: must, phase: p);
    return [
      Checklist(
        id: 's1',
        title: 'School',
        subject: 'Mon to Fri, before 7:30',
        updatedAt: DateTime.now(),
        items: [
          it('s1a', 'Keys'),
          it('s1b', 'Wallet'),
          it('s1c', 'Phone'),
          it('s1d', 'School ID'),
          it('s1e', 'Charger', must: false),
          it('s1f', 'Umbrella', must: false),
          it('s1g', 'Umbrella', p: Phase.back),
          it('s1h', 'Lunch box', must: false, p: Phase.back),
        ],
      ),
      Checklist(
        id: 's2',
        title: 'Gym',
        subject: '',
        updatedAt: DateTime.now(),
        items: [
          it('s2a', 'Towel'),
          it('s2b', 'Water bottle'),
          it('s2c', 'Shoes'),
          it('s2d', 'Earphones', must: false),
        ],
      ),
    ];
  }
}
