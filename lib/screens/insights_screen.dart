import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/mood_entry.dart';
import '../utils/app_theme.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
  
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late final AuthService _authService;
  bool _isLoading = true;
  List<MoodEntry> _entries = [];
  
  @override
  void initState() {
    super.initState();
    _authService = AuthService();
    _loadMoodData();
  }
  
  Future<void> _loadMoodData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final user = _authService.currentUser;
      if (user == null) {
        debugPrint('⚠️ InsightsScreen: No user found');
        return;
      }
      
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moods')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();
      
      debugPrint('📊 Insights loaded moods: count=${snapshot.docs.length}, userId=${user.uid}');
      
      final entries = snapshot.docs
          .map((doc) => MoodEntry.fromMap(doc.data()))
          .toList();
      
      if (mounted) {
        setState(() {
          _entries = entries;
          _isLoading = false;
        });
        debugPrint('📊 Insights state updated: entries=${_entries.length}');
      }
    } catch (e) {
      debugPrint('❌ InsightsScreen: Error loading moods: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.sunsetGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    Text(
                      'Your Insights',
                      style: AppTheme.headingLarge.copyWith(fontSize: 28),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.analytics,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: _buildBody(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '📊',
                style: TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Data Yet',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start logging your moods to see insights and trends.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(),
          const SizedBox(height: 16),
          _buildMoodBreakdownCard(),
        ],
      ),
    );
  }
  
  Widget _buildSummaryCard() {
    final moodCounts = _calculateMoodCounts();
    final mostCommonMood = _getMostCommonMood(moodCounts);
    
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppTheme.sunsetGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.insights,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Summary',
                style: AppTheme.headingMedium.copyWith(fontSize: 22),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Total entries: ${_entries.length}',
            style: AppTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Most common mood: $mostCommonMood',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.primaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMoodBreakdownCard() {
    final moodCounts = _calculateMoodCounts();
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mood Breakdown',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...moodCounts.entries.map((entry) {
              final percentage =
                  (entry.value / _entries.length * 100).toStringAsFixed(1);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key),
                        Text('$percentage% (${entry.value})'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: entry.value / _entries.length,
                      backgroundColor: Colors.grey[200],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  
  Map<String, int> _calculateMoodCounts() {
    final counts = <String, int>{};
    for (final entry in _entries) {
      counts[entry.moodType] = (counts[entry.moodType] ?? 0) + 1;
    }
    return counts;
  }
  
  String _getMostCommonMood(Map<String, int> moodCounts) {
    if (moodCounts.isEmpty) return 'N/A';
    
    String mostCommon = '';
    int maxCount = 0;
    
    moodCounts.forEach((mood, moodCount) {
      if (moodCount > maxCount) {
        maxCount = moodCount;
        mostCommon = mood;
      }
    });
    
    return mostCommon;
  }
}
