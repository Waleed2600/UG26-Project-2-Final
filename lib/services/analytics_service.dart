import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/mood_entry.dart';
import '../models/mood_analytics.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Cache
  MoodAnalytics? _cachedAnalytics;
  DateTime? _cacheTimestamp;
  static const Duration _cacheDuration = Duration(minutes: 5);
  
  bool get _isCacheValid {
    if (_cachedAnalytics == null || _cacheTimestamp == null) return false;
    return DateTime.now().difference(_cacheTimestamp!) < _cacheDuration;
  }
  
  Future<MoodAnalytics> getAnalytics(String userId, {bool forceRefresh = false}) async {
    // Return cached data if valid
    if (!forceRefresh && _isCacheValid) {
      return _cachedAnalytics!;
    }
    
    try {
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));
      
      // Query last 30 days of mood entries
      final snapshot = await _firestore
          .collection('mood_entries')
          .where('userId', isEqualTo: userId)
          .where('timestamp', isGreaterThan: Timestamp.fromDate(thirtyDaysAgo))
          .orderBy('timestamp', descending: false)
          .get();
      
      final entries = snapshot.docs.map((doc) => MoodEntry.fromFirestore(doc)).toList();
      
      // Generate analytics
      final analytics = _generateAnalytics(entries, now);
      
      // Cache the result
      _cachedAnalytics = analytics;
      _cacheTimestamp = DateTime.now();
      
      return analytics;
    } catch (e) {
      debugPrint('Error fetching analytics: $e');
      // Return empty analytics on error
      return _emptyAnalytics();
    }
  }
  
  MoodAnalytics _generateAnalytics(List<MoodEntry> entries, DateTime now) {
    if (entries.isEmpty) {
      return _emptyAnalytics();
    }
    
    // Calculate mood frequency
    final moodFrequency = <String, int>{};
    for (final entry in entries) {
      moodFrequency[entry.moodType] = (moodFrequency[entry.moodType] ?? 0) + 1;
    }
    
    // Calculate daily trend (last 7 days)
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    final recentEntries = entries.where((e) => e.timestamp.isAfter(sevenDaysAgo)).toList();
    final dailyTrend = _calculateDailyTrend(recentEntries, now);
    
    // Generate insights
    final insights = _generateInsights(entries, now);
    
    return MoodAnalytics(
      moodFrequency: moodFrequency,
      dailyTrend: dailyTrend,
      insights: insights,
      generatedAt: now,
    );
  }
  
  List<DailyMoodData> _calculateDailyTrend(List<MoodEntry> entries, DateTime now) {
    final dailyData = <DateTime, Map<String, int>>{};
    final dailySentiments = <DateTime, List<double>>{};
    
    // Group entries by day
    for (final entry in entries) {
      final date = DateTime(entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      
      dailyData[date] ??= {};
      dailyData[date]![entry.moodType] = (dailyData[date]![entry.moodType] ?? 0) + 1;
      
      // Calculate sentiment - MoodEntry doesn't have notes, skip sentiment
      dailySentiments[date] ??= [];
      // Sentiment would come from journal entries, not mood entries
    }
    
    // Create daily data for last 7 days
    final result = <DailyMoodData>[];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final moodCounts = dailyData[date] ?? {};
      final sentiments = dailySentiments[date] ?? [];
      final avgSentiment = sentiments.isEmpty 
          ? 0.0 
          : sentiments.reduce((a, b) => a + b) / sentiments.length;
      
      result.add(DailyMoodData(
        date: date,
        moodCounts: moodCounts,
        averageSentiment: avgSentiment,
      ));
    }
    
    return result;
  }
  
  AnalyticsInsights _generateInsights(List<MoodEntry> entries, DateTime now) {
    // Most common mood
    final moodCounts = <String, int>{};
    for (final entry in entries) {
      moodCounts[entry.moodType] = (moodCounts[entry.moodType] ?? 0) + 1;
    }
    final mostCommon = moodCounts.isEmpty 
        ? 'None' 
        : moodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    
    // Calculate streak
    final sortedEntries = List<MoodEntry>.from(entries)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final streak = _calculateStreak(sortedEntries, now);
    
    // Best day of week
    final dayOfWeekCounts = <int, int>{};
    for (final entry in entries) {
      final day = entry.timestamp.weekday;
      dayOfWeekCounts[day] = (dayOfWeekCounts[day] ?? 0) + 1;
    }
    final bestDay = dayOfWeekCounts.isEmpty 
        ? 'None' 
        : _getDayName(dayOfWeekCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key);
    
    // Average sentiment - MoodEntry doesn't have notes
    // Sentiment would come from journal entries, not mood entries
    final avgSentiment = 0.0;
    
    // Entries this week/month
    final weekAgo = now.subtract(const Duration(days: 7));
    final monthAgo = now.subtract(const Duration(days: 30));
    final entriesThisWeek = entries.where((e) => e.timestamp.isAfter(weekAgo)).length;
    final entriesThisMonth = entries.where((e) => e.timestamp.isAfter(monthAgo)).length;
    
    return AnalyticsInsights(
      mostCommonMood: mostCommon,
      totalEntries: entries.length,
      currentStreak: streak,
      bestDayOfWeek: bestDay,
      averageSentiment: avgSentiment,
      entriesThisWeek: entriesThisWeek,
      entriesThisMonth: entriesThisMonth,
    );
  }
  
  int _calculateStreak(List<MoodEntry> sortedEntries, DateTime now) {
    if (sortedEntries.isEmpty) return 0;
    
    int streak = 0;
    DateTime currentDate = DateTime(now.year, now.month, now.day);
    
    for (final entry in sortedEntries) {
      final entryDate = DateTime(entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      
      if (entryDate == currentDate || entryDate == currentDate.subtract(Duration(days: streak))) {
        if (entryDate != currentDate) streak++;
        currentDate = entryDate;
      } else {
        break;
      }
    }
    
    // Check if logged today
    final today = DateTime(now.year, now.month, now.day);
    final latestDate = DateTime(
      sortedEntries.first.timestamp.year,
      sortedEntries.first.timestamp.month,
      sortedEntries.first.timestamp.day,
    );
    
    if (latestDate == today) streak++;
    
    return streak;
  }
  
  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }
  
  MoodAnalytics _emptyAnalytics() {
    return MoodAnalytics(
      moodFrequency: {},
      dailyTrend: [],
      insights: AnalyticsInsights(
        mostCommonMood: 'None',
        totalEntries: 0,
        currentStreak: 0,
        bestDayOfWeek: 'None',
        averageSentiment: 0.0,
        entriesThisWeek: 0,
        entriesThisMonth: 0,
      ),
      generatedAt: DateTime.now(),
    );
  }
  
  void clearCache() {
    _cachedAnalytics = null;
    _cacheTimestamp = null;
  }
}
