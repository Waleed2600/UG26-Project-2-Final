class SentimentService {
  // Simple keyword-based sentiment analysis
  // Positive: 1.0, Neutral: 0.0, Negative: -1.0
  
  static const List<String> _positiveWords = [
    'happy', 'joy', 'excited', 'great', 'amazing', 'wonderful', 'love',
    'good', 'excellent', 'fantastic', 'beautiful', 'blessed', 'grateful',
    'thankful', 'content', 'peaceful', 'calm', 'hopeful', 'optimistic',
    'proud', 'accomplished', 'motivated', 'energized', 'confident'
  ];

  static const List<String> _negativeWords = [
    'sad', 'angry', 'depressed', 'anxious', 'worried', 'stressed', 'upset',
    'bad', 'terrible', 'awful', 'horrible', 'hate', 'frustrated', 'annoyed',
    'lonely', 'scared', 'afraid', 'nervous', 'overwhelmed', 'exhausted',
    'tired', 'hopeless', 'disappointed', 'hurt', 'pain'
  ];

  double analyzeSentiment(String text) {
    if (text.trim().isEmpty) return 0.0;

    final lowerText = text.toLowerCase();
    final words = lowerText.split(RegExp(r'\W+'));

    int positiveCount = 0;
    int negativeCount = 0;

    for (final word in words) {
      if (_positiveWords.contains(word)) {
        positiveCount++;
      } else if (_negativeWords.contains(word)) {
        negativeCount++;
      }
    }

    final totalSentimentWords = positiveCount + negativeCount;
    if (totalSentimentWords == 0) return 0.0;

    // Calculate sentiment score between -1.0 and 1.0
    final score = (positiveCount - negativeCount) / totalSentimentWords;
    return score.clamp(-1.0, 1.0);
  }

  String getSentimentLabel(double score) {
    if (score > 0.3) return 'Positive';
    if (score < -0.3) return 'Negative';
    return 'Neutral';
  }

  String getSentimentEmoji(double score) {
    if (score > 0.3) return '😊';
    if (score < -0.3) return '😔';
    return '😐';
  }
}
