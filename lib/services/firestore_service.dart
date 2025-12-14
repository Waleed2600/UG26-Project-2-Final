import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/mood_entry.dart';
import '../models/journal_entry.dart';
import '../models/reminder_settings.dart';
import '../models/reminder.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ========== MOOD ENTRIES ==========

  // Add mood entry
  Future<void> addMoodEntry(MoodEntry mood) async {
    try {
      await _db
          .collection('users')
          .doc(mood.userId)
          .collection('moods')
          .doc(mood.moodId)
          .set(mood.toMap());
      debugPrint('🙂 Mood write success: docId=${mood.moodId}, type=${mood.moodType}, userId=${mood.userId}');
    } catch (e) {
      debugPrint('🙂 Mood write failed: $e');
      rethrow;
    }
  }

  // Get mood entries for a user
  Stream<List<MoodEntry>> getMoodEntries(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('moods')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          debugPrint('🙂 Mood stream update: count=${snapshot.docs.length}');
          return snapshot.docs.map((doc) => MoodEntry.fromMap(doc.data())).toList();
        });
  }

  // Get mood entries for date range
  Future<List<MoodEntry>> getMoodEntriesInRange(
      String userId, DateTime start, DateTime end) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('moods')
        .where('timestamp', isGreaterThanOrEqualTo: start)
        .where('timestamp', isLessThanOrEqualTo: end)
        .orderBy('timestamp', descending: true)
        .get();

    debugPrint('🙂 Mood range query: count=${snapshot.docs.length}');
    return snapshot.docs.map((doc) => MoodEntry.fromMap(doc.data())).toList();
  }

  // ========== JOURNAL ENTRIES ==========

  // Add journal entry
  Future<void> addJournalEntry(JournalEntry entry) async {
    try {
      debugPrint('📓 FirestoreService.addJournalEntry: START');
      debugPrint('📓   - Collection path: users/${entry.userId}/journals/${entry.entryId}');
      debugPrint('📓   - Entry data: ${entry.toMap()}');
      
      await _db
          .collection('users')
          .doc(entry.userId)
          .collection('journals')
          .doc(entry.entryId)
          .set(entry.toMap());
      
      debugPrint('📓 Journal write SUCCESS: docId=${entry.entryId}, userId=${entry.userId}, sentiment=${entry.sentimentScore}');
    } catch (e, stackTrace) {
      debugPrint('📓 Journal write FAILED: $e');
      debugPrint('📓 Error type: ${e.runtimeType}');
      debugPrint('📓 Stack trace: $stackTrace');
      
      // Check for specific error types
      if (e.toString().contains('PERMISSION_DENIED')) {
        debugPrint('📓 PERMISSION_DENIED detected - Check Firestore security rules!');
      } else if (e.toString().contains('NOT_FOUND')) {
        debugPrint('📓 NOT_FOUND detected - Firebase project may not be configured correctly');
      }
      
      rethrow;
    }
  }

  // Update journal entry
  Future<void> updateJournalEntry(JournalEntry entry) async {
    try {
      await _db
          .collection('users')
          .doc(entry.userId)
          .collection('journals')
          .doc(entry.entryId)
          .update(entry.toMap());
      debugPrint('📓 Journal update success: docId=${entry.entryId}');
    } catch (e) {
      debugPrint('📓 Journal update failed: $e');
      rethrow;
    }
  }

  // Delete journal entry
  Future<void> deleteJournalEntry(String userId, String entryId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('journals')
          .doc(entryId)
          .delete();
      debugPrint('📓 Journal delete success: docId=$entryId');
    } catch (e) {
      debugPrint('📓 Journal delete failed: $e');
      rethrow;
    }
  }

  // Get journal entries for a user
  Stream<List<JournalEntry>> getJournalEntries(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('journals')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          debugPrint('📓 Journal stream update: count=${snapshot.docs.length}');
          return snapshot.docs
              .map((doc) => JournalEntry.fromMap(doc.data()))
              .toList();
        });
  }

  // Get single journal entry
  Future<JournalEntry?> getJournalEntry(String userId, String entryId) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(userId)
          .collection('journals')
          .doc(entryId)
          .get();
      if (doc.exists) {
        return JournalEntry.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('📓 Journal fetch failed: $e');
      return null;
    }
  }

  // ========== REMINDERS ==========

  // Save reminder settings
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    try {
      await _db
          .collection('users')
          .doc(settings.userId)
          .collection('reminders')
          .doc(settings.reminderId)
          .set(settings.toMap());
      debugPrint('⏰ Reminder save success: reminderId=${settings.reminderId}, userId=${settings.userId}');
    } catch (e) {
      debugPrint('⏰ Reminder save failed: $e');
      rethrow;
    }
  }

  // Get reminder settings for a user
  Future<ReminderSettings?> getReminderSettings(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('reminders')
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        debugPrint('⏰ Reminder fetch success: userId=$userId');
        return ReminderSettings.fromMap(snapshot.docs.first.data());
      }
      debugPrint('⏰ No reminders found for userId=$userId');
      return null;
    } catch (e) {
      debugPrint('⏰ Reminder fetch failed: $e');
      return null;
    }
  }

  // Delete reminder settings
  Future<void> deleteReminderSettings(String userId, String reminderId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('reminders')
          .doc(reminderId)
          .delete();
      debugPrint('⏰ Reminder delete success: reminderId=$reminderId');
    } catch (e) {
      debugPrint('⏰ Reminder delete failed: $e');
      rethrow;
    }
  }

  // ========== REMINDERS (NEW MODEL) ==========

  // Stream all reminders for a user
  Stream<List<Reminder>> streamReminders(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .snapshots()
        .map((snapshot) {
          debugPrint('⏰ Reminders stream update: count=${snapshot.docs.length}, userId=$userId');
          final reminders = snapshot.docs
              .map((doc) {
                try {
                  return Reminder.fromMap(doc.data());
                } catch (e) {
                  debugPrint('⏰ Error parsing reminder ${doc.id}: $e');
                  return null;
                }
              })
              .whereType<Reminder>()
              .toList();
          
          // Sort by time in memory (no composite index needed)
          reminders.sort((a, b) {
            if (a.hour != b.hour) return a.hour.compareTo(b.hour);
            return a.minute.compareTo(b.minute);
          });
          
          return reminders;
        });
  }

  // Add new reminder
  Future<void> addReminder(Reminder reminder) async {
    try {
      debugPrint('⏰ Adding reminder: id=${reminder.id}, title="${reminder.title}", time=${reminder.formattedTime}');
      await _db
          .collection('users')
          .doc(reminder.userId)
          .collection('reminders')
          .doc(reminder.id)
          .set(reminder.toMap());
      debugPrint('⏰ Reminder add success: id=${reminder.id}');
    } catch (e) {
      debugPrint('⏰ Reminder add failed: $e');
      rethrow;
    }
  }

  // Update existing reminder
  Future<void> updateReminder(Reminder reminder) async {
    try {
      debugPrint('⏰ Updating reminder: id=${reminder.id}, enabled=${reminder.enabled}');
      await _db
          .collection('users')
          .doc(reminder.userId)
          .collection('reminders')
          .doc(reminder.id)
          .update(reminder.copyWith(updatedAt: DateTime.now()).toMap());
      debugPrint('⏰ Reminder update success: id=${reminder.id}');
    } catch (e) {
      debugPrint('⏰ Reminder update failed: $e');
      rethrow;
    }
  }

  // Delete reminder
  Future<void> deleteReminder(String userId, String reminderId) async {
    try {
      debugPrint('⏰ Deleting reminder: id=$reminderId');
      await _db
          .collection('users')
          .doc(userId)
          .collection('reminders')
          .doc(reminderId)
          .delete();
      debugPrint('⏰ Reminder delete success: id=$reminderId');
    } catch (e) {
      debugPrint('⏰ Reminder delete failed: $e');
      rethrow;
    }
  }
}
