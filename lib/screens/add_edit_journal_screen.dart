import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../services/sentiment_service.dart';
import '../models/journal_entry.dart';

class AddEditJournalScreen extends StatefulWidget {
  final String userId;
  final JournalEntry? entry;
  final String? mood;
  final String? moodEmoji;

  const AddEditJournalScreen({
    super.key,
    required this.userId,
    this.entry,
    this.mood,
    this.moodEmoji,
  });

  @override
  State<AddEditJournalScreen> createState() => _AddEditJournalScreenState();
}

class _AddEditJournalScreenState extends State<AddEditJournalScreen> {
  final TextEditingController _contentController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final SentimentService _sentimentService = SentimentService();
  bool _isLoading = false;
  double _currentSentiment = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _contentController.text = widget.entry!.content;
      _currentSentiment = widget.entry!.sentimentScore;
    }
    _contentController.addListener(_updateSentiment);
  }

  void _updateSentiment() {
    final sentiment = _sentimentService.analyzeSentiment(_contentController.text);
    setState(() {
      _currentSentiment = sentiment;
    });
  }

  @override
  void dispose() {
    _contentController.removeListener(_updateSentiment);
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.entry != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Entry' : 'New Entry'),
        centerTitle: true,
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteEntry,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Show mood context if coming from mood tracker
            if (widget.mood != null)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                      (_getMoodColor(widget.mood!)).withValues(alpha: 0.2),
                      (_getMoodColor(widget.mood!)).withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getMoodColor(widget.mood!).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.moodEmoji ?? '😊',
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Feeling ${widget.mood}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Write about what\'s on your mind...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.edit_note,
                        color: _getMoodColor(widget.mood!),
                        size: 32,
                      ),
                    ],
                  ),
                ),
              ),
            if (widget.mood != null) const SizedBox(height: 16),
            if (_contentController.text.isNotEmpty)
              Card(
                color: _getSentimentColor(_currentSentiment).withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Text(
                        _sentimentService.getSentimentEmoji(_currentSentiment),
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Sentiment: ${_sentimentService.getSentimentLabel(_currentSentiment)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _getSentimentColor(_currentSentiment),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_contentController.text.isNotEmpty) const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Write your thoughts here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveEntry,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditing ? 'Update' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveEntry() async {
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write something first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Verify user is authenticated
      final currentUser = FirebaseAuth.instance.currentUser;
      debugPrint('📓 Journal save: checking auth, currentUser=${currentUser?.uid}');
      
      if (currentUser == null) {
        debugPrint('📓 Journal save: No user authenticated, attempting sign in');
        // Attempt anonymous sign-in if no user
        final userCredential = await FirebaseAuth.instance.signInAnonymously();
        if (userCredential.user == null) {
          throw Exception('Failed to authenticate user');
        }
        debugPrint('📓 Journal save: Anonymous sign-in success, uid=${userCredential.user!.uid}');
      }
      
      // Get the authenticated user ID
      final userId = FirebaseAuth.instance.currentUser!.uid;
      debugPrint('📓 Journal save: Using userId=$userId');
      
      final sentimentScore = _sentimentService.analyzeSentiment(_contentController.text.trim());
      debugPrint('📓 Journal save: Sentiment analyzed, score=$sentimentScore');
      
      final entry = JournalEntry(
        entryId: widget.entry?.entryId ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,  // Use verified userId, not widget.userId
        content: _contentController.text.trim(),
        sentimentScore: sentimentScore,
        timestamp: widget.entry?.timestamp ?? DateTime.now(),
      );
      
      debugPrint('📓 Journal save: Prepared entry, entryId=${entry.entryId}, contentLength=${entry.content.length}');

      if (widget.entry == null) {
        debugPrint('📓 Journal save: Calling addJournalEntry...');
        await _firestoreService.addJournalEntry(entry);
        debugPrint('📓 Journal save: addJournalEntry completed');
      } else {
        debugPrint('📓 Journal save: Calling updateJournalEntry...');
        await _firestoreService.updateJournalEntry(entry);
        debugPrint('📓 Journal save: updateJournalEntry completed');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.entry == null
                ? 'Entry saved!'
                : 'Entry updated!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        debugPrint('📓 Journal save: Success! Navigating back');
        Navigator.pop(context);
      }
    } catch (e, stackTrace) {
      debugPrint('📓 Journal save FAILED: $e');
      debugPrint('📓 Stack trace: $stackTrace');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteEntry() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && widget.entry != null) {
      try {
        await _firestoreService.deleteJournalEntry(widget.userId, widget.entry!.entryId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Entry deleted'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Color _getSentimentColor(double sentiment) {
    if (sentiment > 0.3) return Colors.green;
    if (sentiment < -0.3) return Colors.red;
    return Colors.grey;
  }

  Color _getMoodColor(String mood) {
    const moodColors = {
      'Happy': Color(0xFFFFC107),
      'Sad': Color(0xFF42A5F5),
      'Angry': Color(0xFFE57373),
      'Anxious': Color(0xFFFF9800),
      'Calm': Color(0xFF4CAF50),
      'Stressed': Color(0xFFEC407A),
      'Excited': Color(0xFFFF9800),
      'Tired': Color(0xFF9C27B0),
    };
    return moodColors[mood] ?? const Color(0xFF4CAF50);
  }
}
