import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/mood_result.dart';
import '../providers/journal_provider.dart';
import '../utils/constants.dart';
import '../widgets/gradient_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/mood_result_card.dart';
import 'history_screen.dart';
import 'trends_screen.dart';
import 'wellness_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _JournalTab(),
      const HistoryScreen(),
      const TrendsScreen(),
      const WellnessScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: GradientBackground(child: SafeArea(child: screens[_navIndex])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        backgroundColor: Colors.transparent,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Journal'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Trends'),
          NavigationDestination(icon: Icon(Icons.spa_outlined), label: 'Wellness'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

class _JournalTab extends StatefulWidget {
  const _JournalTab();

  @override
  State<_JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends State<_JournalTab> {
  final TextEditingController _controller = TextEditingController();
  static const int _maxChars = 1000;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyze(JournalProvider provider) async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something in your journal first.')),
      );
      return;
    }
    await provider.analyzeMood(text);
  }

  Future<void> _save(JournalProvider provider) async {
    final text = _controller.text.trim();
    if (text.isEmpty || provider.lastResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analyze your mood before saving.')),
      );
      return;
    }
    await provider.saveJournal(text, provider.lastResult!);
    _controller.clear();
    setState(() {});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Journal saved successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(now),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                ),
                Text(
                  'How are you feeling?',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            Text(
              DateFormat('h:mm a').format(now),
              style: TextStyle(color: Colors.white.withOpacity(0.85)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                maxLines: 8,
                maxLength: _maxChars,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Write about your day, thoughts, or feelings...',
                  border: InputBorder.none,
                  counterText: '${_controller.text.length}/$_maxChars',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.mic_none_rounded),
                    tooltip: 'Voice input',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Voice input coming soon!'),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed:
                          provider.isAnalyzing ? null : () => _analyze(provider),
                      icon: provider.isAnalyzing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                          provider.isAnalyzing ? 'Analyzing...' : 'Analyze Mood'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (provider.lastResult != null) ...[
          MoodResultCard(result: provider.lastResult!),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () => _save(provider),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Journal'),
            ),
          ),
        ],
        const SizedBox(height: 90),
      ],
    );
  }
}
