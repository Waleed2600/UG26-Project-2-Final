import 'package:cloud_firestore/cloud_firestore.dart';

class Reminder {
  final String id;
  final String userId;
  final String title;
  final int hour; // 0-23
  final int minute; // 0-59
  final List<int> daysOfWeek; // 1=Monday, 7=Sunday, empty=daily
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  Reminder({
    required this.id,
    required this.userId,
    required this.title,
    required this.hour,
    required this.minute,
    List<int>? daysOfWeek,
    this.enabled = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : daysOfWeek = daysOfWeek ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Returns formatted time string (e.g., "09:30 AM")
  String get formattedTime {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  /// Returns true if this reminder repeats daily (no specific days set)
  bool get isDaily => daysOfWeek.isEmpty;

  /// Returns comma-separated day names (e.g., "Mon, Wed, Fri")
  String get daysText {
    if (isDaily) return 'Daily';
    
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final sorted = List<int>.from(daysOfWeek)..sort();
    return sorted.map((day) => dayNames[day - 1]).join(', ');
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'hour': hour,
      'minute': minute,
      'daysOfWeek': daysOfWeek,
      'enabled': enabled,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      hour: map['hour'] ?? 9,
      minute: map['minute'] ?? 0,
      daysOfWeek: map['daysOfWeek'] != null 
          ? List<int>.from(map['daysOfWeek'])
          : [],
      enabled: map['enabled'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Reminder copyWith({
    String? id,
    String? userId,
    String? title,
    int? hour,
    int? minute,
    List<int>? daysOfWeek,
    bool? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
