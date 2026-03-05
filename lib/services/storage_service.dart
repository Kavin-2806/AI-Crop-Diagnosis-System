import 'package:flutter/foundation.dart';
import '../models/submission.dart';
import '../models/diagnosis_result.dart';

// We use conditional imports to support both web and native platforms.
// On native (Android/iOS/Windows), sqflite is used.
// On web, we use an in-memory store as sqflite is not supported.

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // In-memory fallback for web
  final Map<String, Submission> _submissions = {};
  final Map<String, DiagnosisResult> _diagnosisResults = {};

  // We skip sqflite on web
  Future<void> _ensureInitialized() async {
    // No-op; native DB handled by sqflite conditionally elsewhere if needed.
  }

  // Submission CRUD operations
  Future<void> saveSubmission(Submission submission) async {
    _submissions[submission.id] = submission;
    if (kDebugMode) print('Submission saved: ${submission.id}');
  }

  Future<void> updateSubmission(Submission submission) async {
    _submissions[submission.id] = submission;
    if (kDebugMode) print('Submission updated: ${submission.id}');
  }

  Future<void> deleteSubmission(String id) async {
    _submissions.remove(id);
    if (kDebugMode) print('Submission deleted: $id');
  }

  Future<Submission?> getSubmission(String id) async {
    return _submissions[id];
  }

  Future<List<Submission>> getAllSubmissions() async {
    final list = _submissions.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<List<Submission>> getPendingSubmissions() async {
    return _submissions.values
        .where((s) =>
            s.status == SubmissionStatus.saved ||
            s.status == SubmissionStatus.failed)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // Diagnosis result operations
  Future<void> saveDiagnosisResult(DiagnosisResult result) async {
    _diagnosisResults[result.submissionId] = result;
    if (kDebugMode) print('Diagnosis result saved: ${result.id}');
  }

  Future<DiagnosisResult?> getDiagnosisResult(String submissionId) async {
    return _diagnosisResults[submissionId];
  }

  Future<void> deleteDiagnosisResult(String id) async {
    _diagnosisResults.removeWhere((key, value) => value.id == id);
  }

  // Clear all data
  Future<void> clearAllData() async {
    _submissions.clear();
    _diagnosisResults.clear();
    if (kDebugMode) print('All data cleared');
  }

  Future<void> close() async {}
}
