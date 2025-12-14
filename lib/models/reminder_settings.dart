import 'package:cloud_firestore/cloud_firestore.dart';

class ReminderSettings {
  final String reminderId;
  final String userId;
  final String type;
  final DateTime timeOfDay;

  ReminderSettings({
    required this.reminderId,
    required this.userId,
    required this.type,
    required this.timeOfDay,
  });

  Map<String, dynamic> toMap() {
    return {
      'reminderId': reminderId,
      'userId': userId,
      'type': type,
      'timeOfDay': Timestamp.fromDate(timeOfDay),
    };
  }

  factory ReminderSettings.fromMap(Map<String, dynamic> map) {
    return ReminderSettings(
      reminderId: map['reminderId'] ?? '',
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      timeOfDay: (map['timeOfDay'] as Timestamp).toDate(),
    );
  }
}
