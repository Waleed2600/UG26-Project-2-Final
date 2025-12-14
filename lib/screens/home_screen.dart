import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../utils/app_theme.dart';
import '../models/mood_entry.dart';
import 'mood_screen.dart';
import 'journal_screen.dart';
import 'insights_screen.dart';
import 'reminders_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AuthService _authService;
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();
  User? _user;
  bool _isLoading = true;
  String? _errorMessage;
  MoodEntry? _currentMood;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
    _initUser();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initUser() async {
    if (!mounted) return;
    
    try {
      final currentUser = _authService.currentUser;
      
      // Sign in anonymously if no user
      if (currentUser == null) {
        await _authService.signInAnonymously();
      }
      
      if (!mounted) return;
      
      setState(() {
        _user = _authService.currentUser;
        _isLoading = false;
      });
      
      // Reschedule reminders after successful auth
      if (_user != null) {
        _rescheduleReminders(_user!.uid);
        _loadCurrentMood(_user!.uid);
      }
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _rescheduleReminders(String userId) async {
    try {
      debugPrint('⏰ Starting reminder rescheduling for user: $userId');
      
      final snapshot = await _firestoreService
          .streamReminders(userId)
          .first;
      
      final enabledReminders = snapshot.where((r) => r.enabled).toList();
      debugPrint('⏰ Found ${enabledReminders.length} enabled reminders to reschedule');
      
      for (final reminder in enabledReminders) {
        await _notificationService.scheduleReminder(reminder);
      }
      
      debugPrint('⏰ Successfully rescheduled ${enabledReminders.length} reminders');
    } catch (e) {
      debugPrint('⏰ Error rescheduling reminders: $e');
      // Don't throw - this is not critical for app startup
    }
  }

  Future<void> _loadCurrentMood(String userId) async {
    try {
      final moods = await _firestoreService.getMoodEntries(userId).first;
      if (moods.isNotEmpty && mounted) {
        setState(() {
          _currentMood = moods.first; // Most recent mood
        });
      }
    } catch (e) {
      debugPrint('Error loading current mood: $e');
    }
  }

  List<String> _getMoodSuggestions(String moodType) {
    switch (moodType.toLowerCase()) {
      case 'happy':
        return [
          '🎵 Listen to your favorite music',
          '👥 Connect with a friend',
          '🧘 Try mindfulness for 10 minutes',
          '📸 Capture this moment with a photo',
        ];
      case 'sad':
        return [
          '🚶 Take a walk outside',
          '📝 Write down three things you\'re grateful for',
          '💬 Connect with someone who makes you smile',
          '☕ Make yourself a warm beverage',
        ];
      case 'angry':
        return [
          '😤 Take deep breaths, count to 10',
          '🧘 Try a 5-minute meditation',
          '🏃 Do something physical, like jumping jacks',
          '✍️ Write down what\'s bothering you',
        ];
      case 'anxious':
        return [
          '🫁 Do a breathing exercise for 5 minutes',
          '🧹 Organize your space for a sense of control',
          '🎧 Listen to a calming playlist',
          '🌿 Practice progressive muscle relaxation',
        ];
      case 'calm':
        return [
          '📖 Read a few pages of a good book',
          '🍵 Enjoy a peaceful cup of tea',
          '🌅 Spend time appreciating the moment',
          '🎨 Try a creative activity',
        ];
      case 'stressed':
        return [
          '⏸️ Take a 5-minute break',
          '📋 Make a to-do list to feel organized',
          '🧘 Practice deep breathing',
          '💧 Drink a glass of water',
        ];
      case 'excited':
        return [
          '🎉 Channel your energy into something creative',
          '🏃 Do a quick workout or dance',
          '📞 Share your excitement with someone',
          '✅ Use this energy to tackle a task',
        ];
      case 'tired':
        return [
          '😴 Take a short power nap (20 mins)',
          '🧘 Do gentle stretches',
          '☕ Have a healthy snack and water',
          '🌬️ Step outside for fresh air',
        ];
      default:
        return [
          '🧘 Try a quick meditation',
          '🚶 Take a short walk',
          '📝 Journal your thoughts',
          '💚 Practice self-care',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading...', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    // Show error screen if auth failed
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Authentication Failed',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    if (!mounted) return;
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _initUser();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF81C784), Color(0xFF66BB6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.spa,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back!',
                            style: AppTheme.headingLarge.copyWith(fontSize: 28),
                          ),
                          Text(
                            'How are you feeling today?',
                            style: AppTheme.bodyLarge.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (_currentMood != null) _buildCurrentMoodCard(),
                if (_currentMood != null) const SizedBox(height: 16),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildMenuCard(
                        context,
                        'Track Mood',
                        Icons.sentiment_satisfied_alt,
                        const Color(0xFF6B9AC4),
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MoodScreen(userId: _user!.uid),
                          ),
                        ),
                      ),
                      _buildMenuCard(
                        context,
                        'Journal',
                        Icons.book,
                        const Color(0xFF97C4B8),
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JournalScreen(userId: _user!.uid),
                          ),
                        ),
                      ),
                      _buildMenuCard(
                        context,
                        'Insights',
                        Icons.analytics,
                        const Color(0xFFE8B4B8),
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const InsightsScreen(),
                          ),
                        ),
                      ),
                      _buildMenuCard(
                        context,
                        'Reminders',
                        Icons.notifications,
                        const Color(0xFFD4A5A5),
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RemindersScreen(userId: _user!.uid),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentMoodCard() {
    if (_currentMood == null) return const SizedBox.shrink();
    
    final moodColor = AppTheme.moodColors[_currentMood!.moodType] ?? AppTheme.primaryGreen;
    final moodIcon = AppTheme.moodIcons[_currentMood!.moodType];
    final suggestions = _getMoodSuggestions(_currentMood!.moodType);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: moodColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: moodColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  moodIcon,
                  size: 48,
                  color: moodColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Mood',
                      style: AppTheme.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentMood!.moodType,
                      style: AppTheme.headingMedium.copyWith(
                        fontSize: 28,
                        color: moodColor,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MoodScreen(userId: _user!.uid),
                    ),
                  );
                  // Reload mood after returning
                  _loadCurrentMood(_user!.uid);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: moodColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    color: moodColor,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: moodColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: moodColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: moodColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Suggestions for you',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: moodColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...suggestions.map((suggestion) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: moodColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          suggestion,
                          style: AppTheme.bodyMedium.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Hero(
      tag: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withValues(alpha: 0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2E2E2E),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
