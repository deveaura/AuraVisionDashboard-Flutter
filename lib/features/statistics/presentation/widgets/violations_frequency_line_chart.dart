import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../data/models/statistics_model.dart';

class ViolationsFrequencyLineChart extends StatelessWidget {
  final List<FrequencyPerMonth> data;

  const ViolationsFrequencyLineChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Map data to FlSpot list for the line chart
    final spots =
        data.asMap().entries.map((entry) {
          final index = entry.key;
          final e = entry.value;
          return FlSpot(index.toDouble(), e.violationsCount.toDouble());
        }).toList();

    // Define the line chart bar data
    final lineBarData = LineChartBarData(
      spots: spots,
      isCurved: false,
      color: Theme.of(context).colorScheme.primary, // Use primary theme color
      barWidth: 4, // Thickness of the line
      dotData: FlDotData(show: true), // Show dots at data points
      belowBarData: BarAreaData(show: false), // No fill below the line
    );

    // Define titles data for axes
    final titlesData = FlTitlesData(
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index >= 0 && index < data.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  data[index].month,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }
            return const SizedBox();
          },
          interval: 1, // Show every month
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          maxIncluded: false,
        ),
      ),
      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );

    // Define the line chart data
    final lineChartData = LineChartData(
      lineBarsData: [lineBarData],
      titlesData: titlesData,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(show: true),

      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems:
              (spots) =>
                  spots.map((spot) {
                    final month = data[spot.x.toInt()].month;
                    final count = spot.y.toInt();
                    return LineTooltipItem(
                      '$month: $count',
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
        ),

        getTouchedSpotIndicator: (
          LineChartBarData barData,
          List<int> spotIndexes,
        ) {
          return spotIndexes.map((spotIndex) {
            return TouchedSpotIndicatorData(
              // This FlLine paints your vertical line; change its color & width:
              FlLine(color: Colors.red, strokeWidth: 2),
              // This FlDotData paints the dot at the spot (you can customize or hide it):
              FlDotData(show: true),
            );
          }).toList();
        },
        handleBuiltInTouches: true,
      ),
    );

    // Build the widget
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.violationsFrequencyPerMonth,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            Expanded(child: LineChart(lineChartData)),
          ],
        ),
      ),
    );
  }
}
