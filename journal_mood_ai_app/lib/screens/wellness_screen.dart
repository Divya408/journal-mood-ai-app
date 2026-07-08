import 'dart:async';
import 'package:flutter/material.dart';
import '../services/quote_service.dart';
import '../widgets/glass_card.dart';

class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  String _currentQuote = QuoteService.randomQuote();
  String _currentGratitude = QuoteService.randomGratitudePrompt();

  // Meditation timer state
  int _remainingSeconds = 300;
  Timer? _timer;
  bool _isRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 0) {
        t.cancel();
        setState(() => _isRunning = false);
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _resetTimer(int seconds) {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = seconds;
      _isRunning = false;
    });
  }

  String get _formattedTime {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Wellness Space',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 20),

        // Daily quote
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.wb_sunny_outlined),
                  const SizedBox(width: 8),
                  Text('Quote of the Day', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 10),
              Text(QuoteService.dailyQuote(), style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Random quote
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.format_quote),
                      const SizedBox(width: 8),
                      Text('Need Inspiration?', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () =>
                        setState(() => _currentQuote = QuoteService.randomQuote()),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_currentQuote, style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Breathing exercise
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.air),
                  const SizedBox(width: 8),
                  Text('Breathing Exercise', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 10),
              const Text('Box Breathing: Inhale 4s → Hold 4s → Exhale 4s → Hold 4s.'),
              const SizedBox(height: 12),
              const _BreathingAnimation(),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Meditation timer
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.self_improvement),
                  const SizedBox(width: 8),
                  Text('Meditation Timer', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  _formattedTime,
                  style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(onPressed: () => _resetTimer(180), child: const Text('3 min')),
                  OutlinedButton(onPressed: () => _resetTimer(300), child: const Text('5 min')),
                  OutlinedButton(onPressed: () => _resetTimer(600), child: const Text('10 min')),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: _toggleTimer,
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(_isRunning ? 'Pause' : 'Start'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Gratitude prompt
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite_border),
                      const SizedBox(width: 8),
                      Text('Gratitude Prompt', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => setState(
                        () => _currentGratitude = QuoteService.randomGratitudePrompt()),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_currentGratitude),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Positive habits
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.checklist_outlined),
                  const SizedBox(width: 8),
                  Text('Positive Habits Today', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 10),
              const _HabitChecklist(),
            ],
          ),
        ),
        const SizedBox(height: 90),
      ],
    );
  }
}

class _BreathingAnimation extends StatefulWidget {
  const _BreathingAnimation();

  @override
  State<_BreathingAnimation> createState() => _BreathingAnimationState();
}

class _BreathingAnimationState extends State<_BreathingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 0.7 + (_controller.value * 0.5);
          return Container(
            width: 90 * scale,
            height: 90 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  Theme.of(context).colorScheme.primary.withOpacity(0.1),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HabitChecklist extends StatefulWidget {
  const _HabitChecklist();

  @override
  State<_HabitChecklist> createState() => _HabitChecklistState();
}

class _HabitChecklistState extends State<_HabitChecklist> {
  final Map<String, bool> _habits = {
    'Drink 8 glasses of water': false,
    'Get 7-8 hours of sleep': false,
    'Take a short walk': false,
    'Practice 5 minutes of mindfulness': false,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _habits.keys.map((habit) {
        return CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _habits[habit],
          title: Text(habit, style: const TextStyle(fontSize: 14)),
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (v) => setState(() => _habits[habit] = v ?? false),
        );
      }).toList(),
    );
  }
}
