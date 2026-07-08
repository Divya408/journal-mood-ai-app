import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/journal_entry.dart';
import '../models/mood_result.dart';
import '../services/api_service.dart';

class JournalProvider extends ChangeNotifier {
  final Box _box = Hive.box(HiveBoxes.journalBox);
  final Uuid _uuid = const Uuid();

  List<JournalEntry> _entries = [];
  MoodResult? _lastResult;
  bool _isAnalyzing = false;
  String _searchQuery = '';
  String _filterMood = 'All';

  JournalProvider() {
    _loadEntries();
  }

  bool get isAnalyzing => _isAnalyzing;
  MoodResult? get lastResult => _lastResult;
  String get filterMood => _filterMood;

  List<JournalEntry> get entries {
    var list = List<JournalEntry>.from(_entries);
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((e) =>
              e.text.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    if (_filterMood != 'All') {
      list = list.where((e) => e.mood == _filterMood).toList();
    }
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  void _loadEntries() {
    _entries = _box.values
        .map((e) => JournalEntry.fromMap(Map<dynamic, dynamic>.from(e)))
        .toList();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterMood(String mood) {
    _filterMood = mood;
    notifyListeners();
  }

  Future<MoodResult> analyzeMood(String text) async {
    _isAnalyzing = true;
    notifyListeners();
    final result = await ApiService.analyzeMood(text);
    _lastResult = result;
    _isAnalyzing = false;
    notifyListeners();
    return result;
  }

  Future<void> saveJournal(String text, MoodResult result) async {
    final entry = JournalEntry(
      id: _uuid.v4(),
      text: text,
      mood: result.mood,
      confidence: result.confidence,
      explanation: result.explanation,
      recommendation: result.recommendation,
      quote: result.quote,
      affirmation: result.affirmation,
      timestamp: DateTime.now(),
    );
    await _box.put(entry.id, entry.toMap());
    _loadEntries();
  }

  Future<void> updateJournal(String id, String newText) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final updated = _entries[index].copyWith(text: newText);
    await _box.put(id, updated.toMap());
    _loadEntries();
  }

  Future<void> deleteJournal(String id) async {
    await _box.delete(id);
    _loadEntries();
  }

  Future<void> clearAll() async {
    await _box.clear();
    _loadEntries();
  }

  // ---------- Trend / stats helpers ----------

  List<JournalEntry> entriesInRange(DateTime start, DateTime end) {
    return _entries
        .where((e) => e.timestamp.isAfter(start) && e.timestamp.isBefore(end))
        .toList();
  }

  Map<String, int> moodDistribution([List<JournalEntry>? source]) {
    final list = source ?? _entries;
    final Map<String, int> dist = {};
    for (final e in list) {
      dist[e.mood] = (dist[e.mood] ?? 0) + 1;
    }
    return dist;
  }

  static const Set<String> _positiveMoods = {
    'Happy',
    'Calm',
    'Excited',
    'Hopeful'
  };
  static const Set<String> _negativeMoods = {
    'Sad',
    'Angry',
    'Anxious',
    'Fear',
    'Stress',
    'Lonely'
  };

  double positivePercentage([List<JournalEntry>? source]) {
    final list = source ?? _entries;
    if (list.isEmpty) return 0;
    final positive = list.where((e) => _positiveMoods.contains(e.mood)).length;
    return (positive / list.length) * 100;
  }

  double negativePercentage([List<JournalEntry>? source]) {
    final list = source ?? _entries;
    if (list.isEmpty) return 0;
    final negative = list.where((e) => _negativeMoods.contains(e.mood)).length;
    return (negative / list.length) * 100;
  }

  int get journalCount => _entries.length;

  int get longestStreak {
    if (_entries.isEmpty) return 0;
    final days = _entries
        .map((e) =>
            DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day))
        .toSet()
        .toList()
      ..sort();

    int longest = 1;
    int current = 1;
    for (int i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        current++;
        longest = current > longest ? current : longest;
      } else {
        current = 1;
      }
    }
    return longest;
  }
}
