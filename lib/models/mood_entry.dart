import 'package:cloud_firestore/cloud_firestore.dart';

class MoodEntry {
  final String moodId;
  final String userId;
  final String moodType;
  final DateTime timestamp;

  MoodEntry({
    required this.moodId,
    required this.userId,
    required this.moodType,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'moodId': moodId,
      'userId': userId,
      'moodType': moodType,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      moodId: map['moodId'] ?? '',
      userId: map['userId'] ?? '',
      moodType: map['moodType'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }

  factory MoodEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodEntry.fromMap(data);
  }
}
