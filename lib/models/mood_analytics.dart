class MoodAnalytics {
  final Map<String, int> moodFrequency;
  final List<DailyMoodData> dailyTrend;
  final AnalyticsInsights insights;
  final DateTime generatedAt;
  
  MoodAnalytics({
    required this.moodFrequency,
    required this.dailyTrend,
    required this.insights,
    required this.generatedAt,
  });
}

class DailyMoodData {
  final DateTime date;
  final Map<String, int> moodCounts;
  final double averageSentiment;
  
  DailyMoodData({
    required this.date,
    required this.moodCounts,
    required this.averageSentiment,
  });
  
  int get totalEntries => moodCounts.values.fold(0, (sum, count) => sum + count);
  
  String get dominantMood {
    if (moodCounts.isEmpty) return 'None';
    return moodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
}

class AnalyticsInsights {
  final String mostCommonMood;
  final int totalEntries;
  final int currentStreak;
  final String bestDayOfWeek;
  final double averageSentiment;
  final int entriesThisWeek;
  final int entriesThisMonth;
  
  AnalyticsInsights({
    required this.mostCommonMood,
    required this.totalEntries,
    required this.currentStreak,
    required this.bestDayOfWeek,
    required this.averageSentiment,
    required this.entriesThisWeek,
    required this.entriesThisMonth,
  });
}
