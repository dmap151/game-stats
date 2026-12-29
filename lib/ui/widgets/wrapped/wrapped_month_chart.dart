import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/wrapped_calculator.dart';

/// Bar chart of matches per month with the busiest month highlighted.
class WrappedMonthChart extends StatelessWidget {
  final WrappedStats stats;
  final Color color;

  const WrappedMonthChart({
    super.key,
    required this.stats,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final initials = DateFormat.MMM(locale).dateSymbols.STANDALONENARROWMONTHS;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          barTouchData: BarTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (value, _) {
                  final count = stats.matchesPerMonth[value.toInt()];
                  return Text(count == 0 ? '' : '$count', style: labelStyle);
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (value, _) =>
                    Text(initials[value.toInt()], style: labelStyle),
              ),
            ),
          ),
          barGroups: [
            for (final (month, count) in stats.matchesPerMonth.indexed)
              BarChartGroupData(
                x: month,
                barRods: [
                  BarChartRodData(
                    toY: count.toDouble(),
                    width: 14,
                    color: month + 1 == stats.busiestMonth
                        ? color
                        : color.withValues(alpha: 0.45),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
