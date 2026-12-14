import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
    final sum = data.fold<double>(0, (s, p) => s + p.total);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        FadeSlideIn(
          child: Panel(
            glow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(
                  'Spend trends',
                  subtitle: 'Day-wise, weekly, and monthly totals',
                ),
                const SizedBox(height: 14),
                SegmentedButton<ChartRange>(
                  segments: const [
                    ButtonSegment(value: ChartRange.day, label: Text('Daily')),
                    ButtonSegment(
                      value: ChartRange.week,
                      label: Text('Weekly'),
                    ),
                    ButtonSegment(
                      value: ChartRange.month,
                      label: Text('Monthly'),
                    ),
                  ],
                  selected: {range},
                  onSelectionChanged: (s) => setState(() => range = s.first),
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(height: 16),
                if (peak > 0)
                  Row(
                    children: [
                      Expanded(
                        child: _ChartStat('Range total', formatInr(sum)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ChartStat('Peak bar', formatInr(peak)),
                      ),
                    ],
                  ),
                if (peak > 0) const SizedBox(height: 16),
                SizedBox(
                  height: 280,
                  child: peak == 0
                      ? Center(
                          child: Text(
                            'Add some expenses to see charts.',
                            style: GoogleFonts.manrope(
                              color: LedgerColors.muted,
                            ),
                          ),
                        )
                      : BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: peak * 1.22,
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (v) => FlLine(
                                color: Colors.white.withValues(alpha: 0.05),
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
                                  reservedSize: 46,
                                  getTitlesWidget: (v, meta) => Text(
                                    v >= 1000
                                        ? '₹${(v / 1000).toStringAsFixed(0)}k'
                                        : '₹${v.toInt()}',
                                    style: GoogleFonts.manrope(
                                      color: LedgerColors.muted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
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
                                    if (range == ChartRange.day &&
                                        i % 3 != 0 &&
                                        i != data.length - 1) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        data[i].label,
                                        style: GoogleFonts.manrope(
                                          color: LedgerColors.muted,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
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
                                      width: range == ChartRange.day ? 11 : 20,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8),
                                      ),
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          LedgerColors.brass
                                              .withValues(alpha: 0.35),
                                          LedgerColors.brass,
                                          LedgerColors.mint
                                              .withValues(alpha: 0.85),
                                        ],
                                      ),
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
                                    GoogleFonts.manrope(
                                      color: LedgerColors.ink,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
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

class _ChartStat extends StatelessWidget {
  const _ChartStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LedgerColors.voidBlack.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LedgerColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              color: LedgerColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _Point {
  _Point(this.label, this.total);
  final String label;
  final double total;
}
