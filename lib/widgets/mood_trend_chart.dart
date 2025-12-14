import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/mood_analytics.dart';
import '../utils/theme.dart';

class MoodTrendChart extends StatelessWidget {
  final List<DailyMoodData> dailyTrend;
  
  const MoodTrendChart({
    super.key,
    required this.dailyTrend,
  });
  
  @override
  Widget build(BuildContext context) {
    if (dailyTrend.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text('No trend data yet', style: AppTheme.bodyMedium),
        ),
      );
    }
    
    return Container(
      height: 250,
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withValues(alpha: 0.2),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= dailyTrend.length) return const Text('');
                  final date = dailyTrend[value.toInt()].date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      DateFormat('E').format(date),
                      style: AppTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: AppTheme.bodySmall,
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (dailyTrend.length - 1).toDouble(),
          minY: 0,
          maxY: dailyTrend.map((d) => d.totalEntries).reduce((a, b) => a > b ? a : b).toDouble() * 1.2,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                dailyTrend.length,
                (index) => FlSpot(
                  index.toDouble(),
                  dailyTrend[index].totalEntries.toDouble(),
                ),
              ),
              isCurved: true,
              color: AppTheme.primaryColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppTheme.primaryColor,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => Colors.black87,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final date = dailyTrend[spot.x.toInt()].date;
                  return LineTooltipItem(
                    '${DateFormat('MMM d').format(date)}\n${spot.y.toInt()} entries',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }
}
