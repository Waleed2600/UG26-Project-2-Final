import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntry {
  final String entryId;
  final String userId;
  final String content;
  final double sentimentScore;
  final DateTime timestamp;

  JournalEntry({
    required this.entryId,
    required this.userId,
    required this.content,
    this.sentimentScore = 0.0,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'entryId': entryId,
      'userId': userId,
      'content': content,
      'sentimentScore': sentimentScore,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory JournalEntry.fromMap(Map<String, dynamic> map) {
    return JournalEntry(
      entryId: map['entryId'] ?? '',
      userId: map['userId'] ?? '',
      content: map['content'] ?? '',
      sentimentScore: (map['sentimentScore'] ?? 0.0).toDouble(),
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }
}
