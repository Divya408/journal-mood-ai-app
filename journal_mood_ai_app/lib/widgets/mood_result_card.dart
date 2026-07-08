import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/mood_result.dart';
import 'glass_card.dart';

class MoodResultCard extends StatelessWidget {
  final MoodResult result;
  const MoodResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return GlassCardAuto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(result.emoji, style: const TextStyle(fontSize: 42)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.mood,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    _confidenceBar(context),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoRow(context, Icons.psychology_outlined, 'Why', result.explanation),
          const SizedBox(height: 10),
          _infoRow(context, Icons.favorite_outline, 'Recommendation', result.recommendation),
          const SizedBox(height: 10),
          _infoRow(context, Icons.format_quote, 'Quote', result.quote),
          const SizedBox(height: 10),
          _infoRow(context, Icons.self_improvement, 'Affirmation', result.affirmation),
          const Divider(height: 28),
          _chipRow(context),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08, end: 0);
  }

  Widget _confidenceBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: result.confidence,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.3),
              color: result.color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(result.confidence * 100).toStringAsFixed(0)}%'),
      ],
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chipRow(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip(Icons.air, result.breathingExercise, context),
        _chip(Icons.spa_outlined, result.meditationSuggestion, context),
        _chip(Icons.music_note_outlined, result.musicSuggestion, context),
        _chip(Icons.flag_outlined, result.dailyChallenge, context),
      ],
    );
  }

  Widget _chip(IconData icon, String label, BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      backgroundColor: Colors.white.withOpacity(0.35),
    );
  }
}
