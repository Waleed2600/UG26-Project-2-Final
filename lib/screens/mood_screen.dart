import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/mood_entry.dart';
import '../utils/app_theme.dart';

class MoodScreen extends StatefulWidget {
  final String userId;

  const MoodScreen({super.key, required this.userId});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> with TickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  late List<AnimationController> _controllers;
  late List<Animation<double>> _scaleAnimations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      8,
      (index) => AnimationController(
        duration: AppTheme.normalAnimation,
        vsync: this,
      ),
    );
    _scaleAnimations = _controllers
        .map(
          (controller) => Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: controller, curve: Curves.elasticOut),
          ),
        )
        .toList();
    
    // Staggered animation entrance
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 100), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.purpleGradient,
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
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.sentiment_satisfied_alt,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Track Your Mood',
                      style: AppTheme.headingLarge.copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'How are you feeling right now?',
                      style: AppTheme.bodyLarge.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        _buildAnimatedMoodButton(context, 0, 'Happy', '😊', AppTheme.moodColors['Happy']!),
                        _buildAnimatedMoodButton(context, 1, 'Sad', '😢', AppTheme.moodColors['Sad']!),
                        _buildAnimatedMoodButton(context, 2, 'Anxious', '😰', AppTheme.moodColors['Anxious']!),
                        _buildAnimatedMoodButton(context, 3, 'Calm', '😌', AppTheme.moodColors['Calm']!),
                        _buildAnimatedMoodButton(context, 4, 'Stressed', '😫', AppTheme.moodColors['Stressed']!),
                        _buildAnimatedMoodButton(context, 5, 'Excited', '🤩', AppTheme.moodColors['Excited']!),
                        _buildAnimatedMoodButton(context, 6, 'Tired', '😴', AppTheme.moodColors['Tired']!),
                        _buildAnimatedMoodButton(context, 7, 'Angry', '😠', AppTheme.moodColors['Angry']!),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedMoodButton(
    BuildContext context,
    int index,
    String mood,
    String emoji,
    Color color,
  ) {
    return ScaleTransition(
      scale: _scaleAnimations[index],
      child: GestureDetector(
        onTapDown: (_) => _controllers[index].reverse(),
        onTapUp: (_) {
          _controllers[index].forward();
          _saveMood(context, mood);
        },
        onTapCancel: () => _controllers[index].forward(),
        child: Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 56),
              ),
              const SizedBox(height: 12),
              Text(
                mood,
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveMood(BuildContext context, String mood) async {
    try {
      final moodEntry = MoodEntry(
        moodId: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: widget.userId,
        moodType: mood,
        timestamp: DateTime.now(),
      );

      await _firestoreService.addMoodEntry(moodEntry);
      debugPrint('🙂 MoodScreen: Saved mood=$mood, id=${moodEntry.moodId}');

      if (context.mounted) {
        // Show dialog asking if user wants to journal about this mood
        final shouldJournal = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Text(
                  AppTheme.moodEmojis[mood] ?? '😊',
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Feeling $mood?',
                    style: AppTheme.headingMedium.copyWith(
                      color: AppTheme.moodColors[mood] ?? AppTheme.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              'Would you like to write about what\'s making you feel this way?',
              style: AppTheme.bodyMedium.copyWith(
                color: Colors.grey[700],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Skip',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.moodColors[mood] ?? AppTheme.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text(
                  'Yes, Journal',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );

        if (shouldJournal == true) {
          // Navigate to journal screen with mood pre-filled
          if (!context.mounted) return;
          Navigator.pushNamed(
            context,
            '/add_edit_journal',
            arguments: {
              'userId': widget.userId,
              'mood': mood,
              'moodEmoji': AppTheme.moodEmojis[mood],
            },
          ).then((_) {
            // After journaling, go back to home
            if (context.mounted) {
              Navigator.pop(context);
            }
          });
        } else {
          // User skipped journaling, just go back
          if (!context.mounted) return;
          Navigator.pop(context);
        }
      }
    } catch (e) {
      debugPrint('🙂 MoodScreen: Error saving mood: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving mood: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
