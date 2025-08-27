import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Monitor screen for an AI‑Powered Emotional Monitoring & Counseling Escalation System
///
/// Features in this file:
/// 1) Mood Tracker Dashboard (line chart of daily mood scores)
/// 3) Wellness Score (composite score visual + breakdown)
///
/// Integration guide:
/// - Add `fl_chart: ^0.68.0` (or latest) to pubspec.yaml under dependencies.
/// - Use `Navigator.push(context, MaterialPageRoute(builder: (_) => const MonitorScreen()));`
/// - Replace the sample data source `_sampleEntries` with your repository/service call.
/// - Hook your AI insight strings to `insightProvider()` to replace the simple rule-based insights here.

class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key});

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  late List<MoodEntry> _entries; 

  @override
  void initState() {
    super.initState();
    _entries = _sampleEntries();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wellness = WellnessScore.fromMoodEntries(_entries);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          setState(() => _entries = _sampleEntries());
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Section(
              title: 'Wellness Score',
              trailing: Text(
                'Last 30 days',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
              child: WellnessCard(score: wellness.score, breakdown: wellness.breakdown),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Mood Tracker Dashboard',
              trailing: _TimeRangePills(
                onChanged: null, // hook if you add range switching
              ),
              child: MoodChart(entries: _entries),
            ),
          ],
        ),
      ),
    );
  }
}

class MoodEntry {
  final DateTime date;
  final double score;
  final Map<String, double> emotions;

  MoodEntry({required this.date, required this.score, this.emotions = const {}});
}

class WellnessScore {
  final double score;
  final Map<String, double> breakdown; 

  WellnessScore({required this.score, required this.breakdown});

  static WellnessScore fromMoodEntries(List<MoodEntry> entries) {
    if (entries.isEmpty) return WellnessScore(score: 0.0, breakdown: const {'mood': 0, 'consistency': 0, 'variability': 0});
    final scores = entries.map((e) => e.score).toList();
    final avgMood = scores.reduce((a, b) => a + b) / scores.length; // 1..5
    final normMood = (avgMood - 1) / 4; // 0..1

    // Consistency: % of days with check-ins in last 30 days
    final days = entries.map((e) => DateUtils.dateOnly(e.date)).toSet().length;
    final consistency = (days / 30).clamp(0.0, 1.0);

    // Variability: lower variance is better
    final mean = avgMood;
    final variance = scores.map((s) => pow(s - mean, 2)).reduce((a, b) => a + b) / scores.length;
    final std = sqrt(variance);
    final variability = (1 - (std / 2)).clamp(0.0, 1.0); // assume std in 0..2

    final weights = {'mood': 0.5, 'consistency': 0.25, 'variability': 0.25};
    final composite = normMood * weights['mood']! + consistency * weights['consistency']! + variability * weights['variability']!;

    return WellnessScore(score: composite, breakdown: {
      'mood': normMood,
      'consistency': consistency,
      'variability': variability,
    });
  }
}

List<String> generateInsights(List<MoodEntry> entries, WellnessScore wellness) {
  if (entries.isEmpty) return ['No data yet. Try a quick mood check‑in.'];
  final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
  final last7 = sorted.where((e) => e.date.isAfter(DateTime.now().subtract(const Duration(days: 7)))).toList();
  final last14 = sorted.where((e) => e.date.isAfter(DateTime.now().subtract(const Duration(days: 14)))).toList();

  double avg(List<MoodEntry> list) => list.isEmpty ? 0 : list.map((e) => e.score).reduce((a, b) => a + b) / list.length;

  final avg7 = avg(last7);
  final avg14 = avg(last14);
  final trend = (avg7 - avg14).toStringAsFixed(2);

  // Most frequent emotion across entries
  final emotionTotals = <String, double>{};
  for (final e in entries) {
    e.emotions.forEach((k, v) => emotionTotals[k] = (emotionTotals[k] ?? 0) + v);
  }
  final topEmotion = emotionTotals.entries.isEmpty
      ? null
      : (emotionTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;

  final weekendAvg = avg(sorted.where((e) => e.date.weekday == DateTime.saturday || e.date.weekday == DateTime.sunday).toList());
  final weekdayAvg = avg(sorted.where((e) => e.date.weekday >= DateTime.monday && e.date.weekday <= DateTime.friday).toList());

  final insights = <String>[
    'Your 7‑day average mood is ${avg7.toStringAsFixed(2)} (${trend.startsWith('-') ? '↓' : '↑'} $trend vs 14‑day).',
    if (topEmotion != null) 'Dominant emotion lately: ${_title(topEmotion)}.',
    if (weekendAvg > 0 && weekdayAvg > 0)
      'You tend to feel ${weekendAvg >= weekdayAvg ? 'better on weekends' : 'better on weekdays'} (⌀ weekend ${weekendAvg.toStringAsFixed(1)} vs weekday ${weekdayAvg.toStringAsFixed(1)}).',
    if (wellness.score < 0.4)
      'Wellness is low. Consider a brief grounding exercise or reaching out to a counselor.',
    if (wellness.score >= 0.7)
      'Consistency and mood are strong. Keep doing what works for you!'
  ];

  return insights;
}

String _title(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// ——— WIDGETS ———————————————————————————————————————————————————————————

class _Section extends StatelessWidget {
  const _Section({required this.title, this.trailing, required this.child});
  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class WellnessCard extends StatelessWidget {
  const WellnessCard({super.key, required this.score, required this.breakdown});
  final double score; // 0..1
  final Map<String, double> breakdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 110,
                    height: 110,
                    child: CircularProgressIndicator(
                      value: score.clamp(0.0, 1.0),
                      strokeWidth: 10,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${(score * 100).round()}%', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      Text('Wellness', style: theme.textTheme.labelMedium),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BreakdownRow(label: 'Mood', value: breakdown['mood'] ?? 0),
                  _BreakdownRow(label: 'Consistency', value: breakdown['consistency'] ?? 0),
                  _BreakdownRow(label: 'Stability', value: breakdown['variability'] ?? 0),
                  const SizedBox(height: 8),
                  Text(
                    _scoreSummary(score),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  String _scoreSummary(double s) {
    if (s >= 0.8) return 'You’re thriving. Keep your routines and supports going!';
    if (s >= 0.6) return 'You’re doing well. Maintain habits and watch for stressors.';
    if (s >= 0.4) return 'Mixed signals. Try short breaks, journaling, or a walk.';
    return 'Struggling lately. Consider self‑care and talking to a counselor.';
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});
  final String label;
  final double value; // 0..1

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.labelLarge)),
              Text('${(value * 100).round()}%', style: theme.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(minHeight: 10, value: value.clamp(0.0, 1.0)),
          ),
        ],
      ),
    );
  }
}

class MoodChart extends StatelessWidget {
  const MoodChart({super.key, required this.entries});
  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return _EmptyState(
        icon: Icons.sentiment_satisfied_alt,
        title: 'No mood data yet',
        subtitle: 'Start with a quick check‑in to see your trends here.',
      );
    }

    final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
    final minX = 0.0;
    final maxX = (sorted.length - 1).toDouble();

    final spots = <FlSpot>[];
    for (int i = 0; i < sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), sorted[i].score));
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minY: 1,
                  maxY: 5,
                  minX: minX,
                  maxX: maxX,
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 32, interval: 1, getTitlesWidget: (v, meta) => Text(v.toInt().toString())),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: max(1, (sorted.length / 6).floorToDouble()),
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt().clamp(0, sorted.length - 1);
                          final d = sorted[idx].date;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${d.day}/${d.month}', style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      dotData: const FlDotData(show: false),
                      barWidth: 3,
                      belowBarData: BarAreaData(show: true, applyCutOffY: true, cutOffY: 1),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((barSpot) {
                        final idx = barSpot.x.toInt();
                        final e = sorted[idx];
                        return LineTooltipItem(
                          '${e.date.day}/${e.date.month}\nMood ${e.score.toStringAsFixed(1)}',
                          const TextStyle(fontWeight: FontWeight.w600),
                        );
                      }).toList();
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _MoodLegend(),
          ],
        ),
      ),
    );
  }
}

class _MoodLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final labels = const [
      '1 Very low',
      '2 Low',
      '3 Neutral',
      '4 Positive',
      '5 Very positive',
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: labels.map((t) => _Chip(text: t)).toList(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _TimeRangePills extends StatelessWidget {
  const _TimeRangePills({this.onChanged});
  final void Function(String key)? onChanged; // '7d', '14d', '30d'
  @override
  Widget build(BuildContext context) {
    final items = ['7d', '14d', '30d'];
    return Wrap(
      spacing: 8,
      children: items
          .map((k) => GestureDetector(
                onTap: onChanged == null ? null : () => onChanged!(k),
                child: _Chip(text: k),
              ))
          .toList(),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: theme.textTheme.labelLarge),
    );
  }
}

/// ——— SAMPLE DATA (Replace with real repository/service) ————————————————

List<MoodEntry> _sampleEntries() {
  final now = DateTime.now();
  final rand = Random(42);
  final List<MoodEntry> list = [];
  for (int i = 0; i < 30; i++) {
    final d = now.subtract(Duration(days: 29 - i));
    // Simulate a realistic 1–5 mood with slight weekly pattern
    final base = 3 + sin(i / 4) + (i % 7 == 5 || i % 7 == 6 ? 0.3 : 0); // weekends slightly higher
    final noisy = (base + (rand.nextDouble() - 0.5)).clamp(1.0, 5.0);
    list.add(MoodEntry(
      date: d,
      score: noisy,
      emotions: {
        'calm': max(0, 0.4 + (rand.nextDouble() - 0.5) * 0.2),
        'stress': max(0, 0.3 + (rand.nextDouble() - 0.5) * 0.2),
        'joy': max(0, 0.2 + (rand.nextDouble() - 0.5) * 0.2),
        'sadness': max(0, 0.1 + (rand.nextDouble() - 0.5) * 0.2),
      },
    ));
  }
  return list;
}
