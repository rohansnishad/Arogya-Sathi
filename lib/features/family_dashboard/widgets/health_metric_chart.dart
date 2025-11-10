// lib/features/family_dashboard/widgets/health_metric_chart.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HealthMetricChart extends StatelessWidget {
  final double value;
  final double maxValue;
  final String label;
  final Color color;

  const HealthMetricChart({
    super.key,
    required this.value,
    required this.maxValue,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate the percentage for the chart
    final double percentage = (value / maxValue).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sectionsSpace: 0,
                  centerSpaceRadius: 30,
                  sections: [
                    // The main progress section
                    PieChartSectionData(
                      value: percentage * 100,
                      color: color,
                      radius: 10,
                      showTitle: false,
                    ),
                    // The background track
                    PieChartSectionData(
                      value: (1 - percentage) * 100,
                      color: color.withOpacity(0.2),
                      radius: 10,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
              // The text in the center
              Text(
                value.toInt().toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
