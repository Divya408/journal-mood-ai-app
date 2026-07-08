import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/mood_result.dart';
import '../providers/journal_provider.dart';
import '../widgets/glass_card.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  int _rangeIndex = 0; // 0 = week, 1 = month, 2 = year

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();
    final now = DateTime.now();
    final ranges = [
      now.subtract(const Duration(days: 7)),
      now.subtract(const Duration(days: 30)),
      now.subtract(const Duration(days: 365)),
    ];
    final entries = provider.entriesInRange(ranges[_rangeIndex], now.add(const Duration(days: 1)));
    final distribution = provider.moodDistribution(entries);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Mood Trends',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Weekly')),
            ButtonSegment(value: 1, label: Text('Monthly')),
            ButtonSegment(value: 2, label: Text('Yearly')),
          ],
          selected: {_rangeIndex},
          onSelectionChanged: (s) => setState(() => _rangeIndex = s.first),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
                child: _statCard(context, 'Journals', '${entries.length}', Icons.book_outlined)),
            const SizedBox(width: 12),
            Expanded(
                child: _statCard(context, 'Streak', '${provider.longestStreak} days',
                    Icons.local_fire_department_outlined)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                context,
                'Positive',
                '${provider.positivePercentage(entries).toStringAsFixed(0)}%',
                Icons.sentiment_satisfied_alt,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                context,
                'Negative',
                '${provider.negativePercentage(entries).toStringAsFixed(0)}%',
                Icons.sentiment_dissatisfied,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mood Distribution', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              if (distribution.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Not enough data yet.')),
                )
              else
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: distribution.entries.map((e) {
                        final color = MoodResult.moodColors[e.key] ?? Colors.grey;
                        return PieChartSectionData(
                          value: e.value.toDouble(),
                          title: e.key,
                          color: color,
                          radius: 70,
                          titleStyle: const TextStyle(
                              fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mood Frequency (Bar)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: distribution.isEmpty
                    ? const Center(child: Text('Not enough data yet.'))
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final moods = distribution.keys.toList();
                                  if (value.toInt() >= moods.length) return const SizedBox();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      moods[value.toInt()].substring(0, 3),
                                      style: const TextStyle(fontSize: 9),
                                    ),
                                  );
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: distribution.entries.toList().asMap().entries.map((e) {
                            final color = MoodResult.moodColors[e.value.key] ?? Colors.grey;
                            return BarChartGroupData(x: e.key, barRods: [
                              BarChartRodData(
                                toY: e.value.value.toDouble(),
                                color: color,
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ]);
                          }).toList(),
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GlassCardAuto(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mood Over Time (Line)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: entries.isEmpty
                    ? const Center(child: Text('Not enough data yet.'))
                    : LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: entries.reversed.toList().asMap().entries.map((e) {
                                final score = _moodScore(e.value.mood);
                                return FlSpot(e.key.toDouble(), score);
                              }).toList(),
                              isCurved: true,
                              color: Theme.of(context).colorScheme.primary,
                              barWidth: 3,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.15),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 90),
      ],
    );
  }

  double _moodScore(String mood) {
    const positive = {'Happy', 'Calm', 'Excited', 'Hopeful'};
    const negative = {'Sad', 'Angry', 'Anxious', 'Fear', 'Stress', 'Lonely'};
    if (positive.contains(mood)) return 1;
    if (negative.contains(mood)) return -1;
    return 0;
  }

  Widget _statCard(BuildContext context, String label, String value, IconData icon) {
    return GlassCardAuto(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
