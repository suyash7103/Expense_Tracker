import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../services/formatters.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum ChartRange { day, week, month }

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  ChartRange range = ChartRange.day;

  List<_Point> _data() {
    final expenses = LedgerStore.instance.expenses;
    final now = DateTime.now();
    if (range == ChartRange.day) {
      return List.generate(14, (i) {
        final d = dateOnly(now).subtract(Duration(days: 13 - i));
        final total = expenses
            .where((e) => dateOnly(e.date) == d)
            .fold<double>(0, (s, e) => s + e.amount);
        return _Point(formatDateShort(d), total);
      });
    }
    if (range == ChartRange.week) {
      return List.generate(6, (i) {
        final ref = now.subtract(Duration(days: (5 - i) * 7));
        final start = startOfWeek(ref);
        final end = start.add(const Duration(days: 6, hours: 23));
        final total = expenses
            .where((e) => !e.date.isBefore(start) && !e.date.isAfter(end))
            .fold<double>(0, (s, e) => s + e.amount);
        return _Point(formatDateShort(start), total);
      });
    }
    return List.generate(6, (i) {
      final ref = DateTime(now.year, now.month - (5 - i), 1);
      final start = startOfMonth(ref);
      final end = endOfMonth(ref);
      final total = expenses
          .where((e) => !e.date.isBefore(start) && !e.date.isAfter(end))
          .fold<double>(0, (s, e) => s + e.amount);
      return _Point(formatMonth(ref), total);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _data();
    final peak = data.fold<double>(0, (m, p) => p.total > m ? p.total : m);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        FadeSlideIn(
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Spend trends',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Day-wise, weekly, and monthly totals',
                  style: TextStyle(color: LedgerColors.muted),
                ),
                const SizedBox(height: 14),
                SegmentedButton<ChartRange>(
                  segments: const [
                    ButtonSegment(value: ChartRange.day, label: Text('Daily')),
                    ButtonSegment(
                        value: ChartRange.week, label: Text('Weekly')),
                    ButtonSegment(
                        value: ChartRange.month, label: Text('Monthly')),
                  ],
                  selected: {range},
                  onSelectionChanged: (s) => setState(() => range = s.first),
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      return states.contains(WidgetState.selected)
                          ? LedgerColors.ink
                          : LedgerColors.muted;
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 260,
                  child: peak == 0
                      ? const Center(
                          child: Text(
                            'Add some expenses to see charts.',
                            style: TextStyle(color: LedgerColors.muted),
                          ),
                        )
                      : BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: peak * 1.2,
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (v) => FlLine(
                                color: Colors.white.withValues(alpha: 0.06),
                                strokeWidth: 1,
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 44,
                                  getTitlesWidget: (v, meta) => Text(
                                    v >= 1000
                                        ? '₹${(v / 1000).toStringAsFixed(0)}k'
                                        : '₹${v.toInt()}',
                                    style: const TextStyle(
                                      color: LedgerColors.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, meta) {
                                    final i = v.toInt();
                                    if (i < 0 || i >= data.length) {
                                      return const SizedBox.shrink();
                                    }
                                    // Show fewer labels on dense daily chart
                                    if (range == ChartRange.day &&
                                        i % 3 != 0 &&
                                        i != data.length - 1) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        data[i].label,
                                        style: const TextStyle(
                                          color: LedgerColors.muted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            barGroups: [
                              for (var i = 0; i < data.length; i++)
                                BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: data[i].total,
                                      width: range == ChartRange.day ? 10 : 18,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6),
                                      ),
                                      color: LedgerColors.amber,
                                    ),
                                  ],
                                ),
                            ],
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (_) => LedgerColors.elevated,
                                getTooltipItem: (group, gIdx, rod, rIdx) {
                                  return BarTooltipItem(
                                    '${data[group.x].label}\n${formatInr(rod.toY)}',
                                    const TextStyle(
                                      color: LedgerColors.ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Point {
  _Point(this.label, this.total);
  final String label;
  final double total;
}
